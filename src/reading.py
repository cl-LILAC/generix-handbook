"""Render the checked Handbook snapshot as a reflowable book and a print document.

No registry access, Markdown re-parsing or executable examples. The only inputs are
an edition's JSON, its figures, and the reading styles in this repository.
"""
import argparse
import hashlib
import json
import os
import re
import zipfile
from html import escape as esc
from pathlib import Path
from urllib.parse import quote

STYLE = Path(__file__).resolve().parents[1] / 'preview' / 'reading.css'
TITLE = 'Generix Handbook'
LAYERS = {'hacker': 'Lisp', 'designer': 'Architecture'}
MARKUP = re.compile(r'(\x60\x60.*?\x60\x60|\x60[^\x60]*\x60|\*\*[^*]+\*\*|\*[^*]+\*)')
XML = '<?xml version="1.0" encoding="utf-8"?>'
BASE = 'https://github.com/cl-LILAC/'


def slug(value):
    if not re.fullmatch('[A-Za-z0-9_][A-Za-z0-9._-]*', value):
        raise ValueError(f'Unexpected identifier {value!r}')
    return value


def a(url, text):
    return f'<a href="{esc(url)}">{text}</a>'


def title(tag, text):
    return f'<p class="eyebrow">{esc(tag)}</p><h1>{esc(text)}</h1>'


def fig_name(name):
    return f'figures/{slug(name)}.png'


def xhtml(name, body):
    return (XML + '<!DOCTYPE html><html xmlns="http://www.w3.org/1999/xhtml" '
            'xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="en" lang="en">'
            f'<head><title>{esc(name)}</title>'
            '<link rel="stylesheet" type="text/css" href="reading.css" /></head>'
            f'<body>{body}</body></html>')


class Reading:
    def __init__(self, edition, out, epub):
        self.base = edition
        self.out = out
        self.epub = epub
        self.d = json.loads((edition / 'handbook.json').read_text(encoding='utf-8'))
        self.repos = self.d['repos']
        self.chapters = self.d['pages']
        self.volumes = self.d['volumes']
        # New chapters may have no recorded review. Keep the last known
        # review date for the book, and keep their individual warning visible.
        dates = [p['verified'].split()[0] for p in self.chapters if p.get('verified')]
        if not dates:
            raise ValueError('This edition has no recorded review date')
        self.date = max(dates)
        self.numbers = {p['id']: f'{n:02d}' for n, p in enumerate(self.chapters, 1)}
        self.figures = {fig_name(im['name']) for p in self.chapters
                        for f in p['figures'] for im in f['images']}
        self.files = {f['name']: f'listing-{i:02d}' for i, f in enumerate(self.d['files'], 1)}
        self.sections = {}
        self.contents = []

    def url(self, doc, fragment=None):
        target = slug(doc) + ('--' + slug(fragment) if fragment else '')
        return (doc + '.xhtml' if self.epub else '') + '#' + target

    def cross_reference(self, doc, label, fragment=None):
        url = self.url(doc, fragment)
        if not self.epub:
            # Keep the folio attached to the final word, even in a narrow line.
            label += f'<span class="jump"> p. <span data-for="{url[1:]}">000</span></span>'
        return a(url, label)

    def source(self, part, label):
        repo, path = part['source'].split('/', 1)
        rev = self.repos[repo]
        if not re.fullmatch('[a-f0-9]{40}', rev or ''):
            return label
        line = part.get('source-line')
        url = f'{BASE}{slug(repo)}/blob/{rev}/{quote(path)}'
        return a(url + (f'#L{int(line)}' if line else ''), label)

    def inline(self, text):
        result = []
        for s in MARKUP.split(text):
            if s.startswith('`') and s.endswith('`'):
                raw = s.strip('`')
                code = f'<code>{esc(raw)}</code>'
                if raw.startswith('examples/') and raw[9:] in self.files:
                    code = self.cross_reference(self.files[raw[9:]], code)
                result.append(code)
            elif s.startswith('**') and s.endswith('**') and len(s) > 4:
                result.append(f'<strong>{self.inline(s[2:-2])}</strong>')
            elif s.startswith('*') and s.endswith('*') and len(s) > 2:
                result.append(f'<em>{esc(s[1:-1])}</em>')
            else:
                result.append(esc(s))
        return ''.join(result)

    def piece(self, part):
        if isinstance(part, str):
            return self.inline(part)
        kind, label = part['kind'], esc(part['label'])
        if kind == 'anchor':
            return ''
        if kind == 'link':
            doc, _, fragment = part['target'].partition('#')
            return self.cross_reference('ch-' + doc, label, fragment)
        tag = 'kbd' if kind == 'key' else 'code' if kind in ('file', 'sym', 'cmd', 'mcp') else 'span'
        return self.source(part, f'<{tag}>{label}</{tag}>')

    def image(self, name, alt):
        path = fig_name(name)
        if path not in self.figures:
            raise ValueError(f'Missing figure {name}')
        if not self.epub:
            path = quote(os.path.relpath(self.base / path, self.out))
        return f'<img src="{path}" alt="{esc(alt)}" />'

    def diagram(self, key):
        """Preserve actual recorded tile geometry in readers without JavaScript."""
        out = ['<div class="recording">']
        for frame in self.d[key]:
            out.append('<figure class="tile"><div class="map">')
            for tile in frame['tiles']:
                x, y, w, h = tile['rect']
                name = tile['name']
                width, height = frame['width'], frame['height']
                css = (f'left:{100*x/width:.2f}%;top:{100*y/height:.2f}%;'
                       f'width:{100*w/width:.2f}%;height:{100*h/height:.2f}%')
                cls = 'focused' if name == frame['focus'] else 'window'
                out.append(f'<span class="{cls}" style="{css}">{esc(name)}</span>')
            out.append('</div><figcaption>' + esc(frame['step']) + '<br />'
                       + esc(frame['activity'].upper()) + ' · focus ' + esc(frame['focus'])
                       + '</figcaption></figure>')
        out.append('</div>')
        return ''.join(out)

    def supplement(self, page, anchor):
        for f in page['figures']:
            if anchor == f['anchor']:
                for im in f['images']:
                    mark = '' if im['title'].endswith(('.', '!', '?', '…')) else '.'
                    yield ('<figure>' + self.image(im['name'], im['title'])
                           + '<figcaption><b>' + esc(im['title']) + mark + '</b> '
                           + esc(im['caption']) + '</figcaption></figure>')
        pair = page['id'], anchor
        if pair == ('bindings', 'stock'):
            yield '<p>See the ' + self.cross_reference('shortcuts', 'stock shortcut table') + ' in the appendix.</p>'
        if pair in [('windows', 'third'), ('dividing', 'exchange')]:
            yield self.diagram('moves' if page['id'] == 'dividing' else 'layout')

    def observation(self, ident, anchor):
        """Print a run after the experiment, leaving space to predict the answer."""
        pair = ident, anchor
        samples = self.d['recordings']
        if pair == ('editor', 'point'):
            state = samples[ident]
            caption = 'Forms captured by the editor, before evaluation'
            columns = 'Position', 'EVAL FORM'
            rows = [('Inside the sum', state['forms'][0][6]),
                    ('Sum selected', state['marked']),
                    ('Inside the subtraction', state['forms'][1][2])]
        elif pair == ('nyxt', 'excerpt'):
            state = samples[ident]
            prefix = state['prefix']
            caption = 'Notes from the test messages, with the filler folded'
            columns = 'Route', 'Excerpt'
            rows = []
            for name, key in [('Desk button', 'desk'), ('Space g w', 'preset'),
                              ('Space g w without a selection', 'empty')]:
                # These three recordings contain only plain ASCII in the excerpt.
                excerpt = re.search(r':excerpt "([^"]*)"', state[key]).group(1)
                if excerpt == prefix:
                    excerpt = prefix.split('.')[0] + ' […]'
                rows.append((name, excerpt))
        elif pair == ('attention', 'drop'):
            caption = 'Prompt 7 in the test model. No answer was sent.'
            columns = 'Event', 'Pending', 'Newest local item'
            rows = []
            for state in samples[ident]:
                item = state['history'][0]
                status = item['resolution'] or item['status']
                rows.append((state['step'], state['pending'], f"#{item['id']} · {status}"))
        elif pair == ('services', 'ack'):
            caption = 'Each choice starts with a fresh copy of the same mock fault.'
            columns = 'Choice', 'State', 'Failed / faults'
            rows = [((s['choice'] or 'before').replace('-', ' ').capitalize(),
                     s['state'], f"{s['failed']} / {s['faults']}") for s in samples[ident]]
        else:
            return
        yield '<table class="observation"><caption>' + esc(caption) + '</caption><thead><tr>'
        yield ''.join('<th scope="col">' + esc(cell) + '</th>' for cell in columns)
        yield '</tr></thead><tbody>'
        for row in rows:
            yield '<tr>' + ''.join('<td>' + esc(str(cell)) + '</td>' for cell in row) + '</tr>'
        yield '</tbody></table>'

    def chapter(self, p, volume):
        ident = p['id']
        doc = 'ch-' + ident
        num = self.numbers[ident]
        yield title('Chapter ' + num + '   /   ' + volume['label'], p['title'])
        yield f'<p class="lead">{esc(p["precis"])}</p>'
        if p['verification'] != 'current':
            yield '<p class="alert">Working copy. Sources may have changed since review.</p>'
        items, code, live, section = None, None, False, None
        for line in p['lines']:
            kind, parts = line['kind'], list(line['parts'])
            first = parts[0] if parts and isinstance(parts[0], str) else ''
            if kind == 'blank':
                continue
            match = re.match(r'^(\d+\. |- )', first) if kind == 'text' else None
            group = ('ul' if first.startswith('-') else 'ol') if match else None
            if group != items:
                if items:
                    yield f'</{items}>'
                if group:
                    yield f'<{group}>'
                items = group
            if kind == 'fence':
                if code is None:
                    code, live = [], 'live' in first.split()
                else:
                    if live:
                        yield '<p class="alert">Live Lisp · Read the scope and effects before running.</p>'
                    block = esc('\n'.join(code))
                    yield f'<pre><code>{block}</code></pre>'
                    code = None
                continue
            if kind == 'code':
                code.append(first)
                continue
            anchor = next((q['target'] for q in parts
                           if isinstance(q, dict) and q['kind'] == 'anchor'), None)
            attr = f' id="{doc}--{slug(anchor)}"' if anchor else ''
            if kind == 'heading':
                yield from self.observation(ident, section)
                section = anchor
                if first.startswith('# '):
                    continue
                tag = 'h2' if first.startswith('## ') else 'h3'
                parts[0] = first.lstrip('# ')
                if tag == 'h2' and line['layer'] in LAYERS:
                    attr += ' class="layer"'
                elif tag == 'h2' and parts[0] == 'See also':
                    attr += ' class="related"'
            elif match:
                tag = 'li'
                if group == 'ol':
                    attr += f' value="{int(first[:match.end()-2])}"'
                parts[0] = first[match.end():]
            elif first.startswith('> '):
                tag = 'blockquote'
                parts[0] = first[2:]
            elif kind == 'text':
                tag = 'p'
            else:
                raise ValueError(kind)
            body = ''.join(self.piece(q) for q in parts).strip()
            yield f'<{tag}{attr}>{body}</{tag}>'
            if anchor:
                yield from self.supplement(p, anchor)
        if items:
            yield f'</{items}>'
        yield from self.observation(ident, section)
        if code is not None:
            raise ValueError(f'Unclosed listing in {ident}')
        if p['examples']:
            yield '<p class="more">Examples in this book ' + ' · '.join(
                self.cross_reference(self.files[file], esc(file)) for file in p['examples']) + '</p>'
        yield ('<p class="back">' + self.cross_reference('vol-' + volume['id'], esc(volume['label']) + ' contents')
               + '  /  ' + self.cross_reference('contents', 'All volumes') + '  /  '
               + self.cross_reference('sources', 'Sources') + '</p>')

    def toc(self, doc, label, number=None):
        n = f'<span class="num">{number}</span>' if number else ''
        folio = '' if self.epub else f'<span class="folio" data-for="{doc}"></span>'
        return '<li>' + a(self.url(doc), n + esc(label) + folio) + '</li>'

    def location(self, pid):
        if self.epub:
            return self.numbers[pid]
        # Reserve room for the same number of digits in both print passes.
        return f'<span class="locator" data-for="ch-{slug(pid)}">000</span>'

    def route(self, label, steps):
        jumps = []
        for pid in steps:
            p = next(ch for ch in self.chapters if ch['id'] == pid)
            jumps.append(a(self.url('ch-' + pid), f'{self.location(pid)} {esc(p["label"])}'))
        return f'<p class="route"><strong>{esc(label)}</strong><br />' + ' → '.join(jumps) + '</p>'

    def opening(self):
        yield title('Reading guide', 'Where to begin')
        yield ('<p class="lead">Start at the clock. Before the second click, predict what will happen '
               'to the first window. Now try opening it by name.</p>')
        unit = 'chapters' if self.epub else 'pages'
        yield ('<p>Try the first part of a chapter at the desktop. '
               '<strong>Under the hood</strong> takes you into the running Lisp image. '
               '<strong>System design</strong> asks who owns the state when the answers disagree. '
               f'The numbers below are {unit}.</p>')
        for route in self.d['routes']:
            yield self.route(route['question'], route['chapters'])
        yield ('<p class="alert">Use sample data. A practice window still runs with your permissions. '
               'Use the inner λ menu. The host can take Super shortcuts. '
               'Read each example before trying it.</p>')
        yield ('<p>Chapter links stay in the book. Definition links open the '
               + self.cross_reference('sources', 'reviewed source revisions') + ' on GitHub. '
               'The offline HTML edition adds search and interactive experiments.</p>')

    def reading_order(self):
        self.add('cover', TITLE, [
            '<img src="cover.svg" alt="Generix Handbook. From a click to a live Lisp system. '
            'Settings, Inspector and Listener in a tiled workspace." />'
        ] if self.epub else [
            '<p class="imprint">cl-LILAC  /  Draft edition</p>',
            '<h1>Generix<br />Handbook</h1>',
            '<p class="subtitle">From a click to a live Lisp system</p>',
            self.image('clock', 'The Generix desktop with the Listener and Calendar open'),
            '<p class="edition">' + esc(self.date) + f'  /  {len(self.volumes)} volumes  /  {len(self.chapters)} chapters</p>',
            '<p>' + self.cross_reference('guide', 'Reading guide') + '  /  '
            + self.cross_reference('contents', 'Contents') + '</p>',
            '<p class="blurb">Change a shortcut. Trace a running program across windows and machines. '
            'Build a window and measure exactly what gets redrawn.</p>'])
        self.add('guide', 'Where to begin', self.opening())
        volumes = [(f'vol-{v["id"]}', v['title']) for v in self.volumes]
        back = [('shortcuts', 'Stock shortcuts'), ('index', 'Reference index'),
                ('listings', 'Example files'), ('sources', 'Sources and revisions')]
        self.add('contents', 'Contents', [
            title('Generix Handbook', 'Contents'), '<ol class="toc shelf">',
            *(self.toc(doc, name, f'{n:02d}') for n, (doc, name) in enumerate(volumes, 1)),
            '</ol><h2>Appendices</h2><ol class="toc shelf">',
            *(self.toc(doc, name) for doc, name in back), '</ol>'])
        for n, v in enumerate(self.volumes, 1):
            chapters = [p for p in self.chapters if p['volume'] == v['id']]
            guide = [title(f'Volume {n:02d}', v['title']), f'<p class="lead">{esc(v["intro"])}</p>',
                     '<ol class="toc">']
            for p in chapters:
                if p['group']:
                    guide.append(f'<li class="group">{esc(p["group"])}</li>')
                guide.append(self.toc('ch-' + p['id'], p['title'], self.numbers[p['id']]))
            guide.append('</ol>')
            self.add('vol-' + v['id'], v['title'], guide)
            for p in chapters:
                self.add('ch-' + p['id'], p['title'], self.chapter(p, v), child=True)
        self.add('shortcuts', back[0][1], self.shortcuts())
        self.add('index', back[1][1], self.index())
        self.add('listings', back[2][1], [
            title('Appendix', 'Example files'),
            '<p>The following listings are for study. Some require the surrounding checkout. '
            'Use the original files for execution. Line wraps in long expressions are for reading.</p>',
            '<ol class="toc">', *(self.toc(doc, name) for name, doc in self.files.items()), '</ol>'])
        for f in self.d['files']:
            self.add(self.files[f['name']], f['name'], [
                title('Example file', f['name']),
                '<pre class="listing"><code>' + esc(f['text']) + '</code></pre>'], child=True)
        self.add('sources', back[3][1], self.sources())

    def add(self, doc, name, body, child=False):
        if child:
            self.contents[-1][1].append(doc)
        else:
            self.contents.append((doc, []))
        if doc in self.sections:
            raise ValueError(f'Duplicate section {doc}')
        self.sections[doc] = name, f'<section id="{slug(doc)}">\n' + '\n'.join(body) + '\n</section>'

    def shortcuts(self):
        yield title('Appendix', 'Stock shortcuts')
        yield ('<p>These are the published global bindings. Compare them with the '
               + self.cross_reference('ch-bindings', 'live map', 'lookup') + ' before moving a key. '
               'Different arguments can give the same command different effects.</p>')
        yield '<table><thead><tr><th>Shortcut</th><th>Command</th></tr></thead><tbody>'
        for row in self.d['shortcuts']:
            keys = '<br />'.join(esc(key) for key in row['chords'])
            command = self.source(row, esc(row['label']))
            yield f'<tr><td><kbd>{keys}</kbd></td><td><code>{command}</code></td></tr>'
        yield '</tbody></table>'

    def index(self):
        yield title('Appendix', 'Reference index')
        unit = 'chapter number' if self.epub else 'opening page'
        yield (f'<p>Select a name to read its definition on GitHub. Each number gives the {unit} '
               'of a discussion in this book. A star marks a general introduction to the category.</p>')
        categories = {'app': 'Applications', 'mode': 'Workbench modes', 'cmd': 'Commands',
                      'setting': 'Settings', 'tour': 'Tours', 'mcp': 'Agent tools',
                      'protocol': 'Protocols', 'presentation': 'Presentation types',
                      'cli': 'Command lines', 'glish': 'glish shell'}
        for kind, label in categories.items():
            yield f'<h2>{label}</h2><ul class="refs">'
            entries = [e for e in self.d['catalog'] if e['kind'] == kind]
            for entry in sorted(entries, key=lambda e: e['label'].casefold()):
                direct = entry['chapters']
                pages = direct or [entry['guide']]
                links = [a(self.url('ch-' + pid), self.location(pid)) for pid in pages]
                name = entry['label'] if kind == 'app' else entry['target']
                yield ('<li>' + self.source(entry, esc(name)) + '  ' + ', '.join(links)
                       + ('' if direct else '*') + '</li>')
            yield '</ul>'

    def sources(self):
        yield title('Appendix', 'Sources and revisions')
        yield ('<p>The chapters are drafts checked against these versions. Local settings, '
               'reloaded definitions and a different session can change what you see. '
               'To compare a newer build, start with ' +
               self.cross_reference('ch-maintaining', 'the maintenance chapter') + '.</p>')
        yield '<ul class="versions">'
        for repo, rev in self.repos.items():
            value = a(BASE + slug(repo) + '/tree/' + rev, rev) if re.fullmatch(
                '[a-f0-9]{40}', rev or '') else 'working copy'
            yield f'<li><strong>{esc(repo)}</strong><br /><code>{value}</code></li>'
        yield '</ul><p>' + a(BASE + 'generix-handbook', 'Handbook project and examples') + '</p>'

    def navigation(self):
        def entry(doc):
            return a(self.url(doc), esc(self.sections[doc][0]))

        yield '<nav epub:type="toc" id="toc"><h1>Contents</h1><ol>'
        for doc, children in self.contents:
            yield '<li>' + entry(doc)
            if children:
                yield '<ol>' + ''.join(f'<li>{entry(c)}</li>' for c in children) + '</ol>'
            yield '</li>'
        yield '</ol></nav>'

    def package(self):
        contents = {'nav.xhtml': xhtml('Contents', ''.join(self.navigation())).encode(),
                    'reading.css': STYLE.read_bytes(), 'cover.svg': STYLE.with_name('cover.svg').read_bytes()}
        for doc, (_, body) in self.sections.items():
            contents[doc + '.xhtml'] = xhtml(self.sections[doc][0], body).encode()
        for path in sorted(self.figures):
            contents[path] = (self.base / path).read_bytes()
        manifest = []
        digest = hashlib.sha256()
        for n, (path, raw) in enumerate(contents.items()):
            ext = path.rsplit('.', 1)[-1]
            mime = {'css': 'text/css', 'xhtml': 'application/xhtml+xml',
                    'png': 'image/png', 'svg': 'image/svg+xml'}[ext]
            key = path.split('.')[0] if ext == 'xhtml' else f'asset-{n}'
            props = {'nav.xhtml': 'nav', 'cover.svg': 'cover-image'}
            prop = f' properties="{props[path]}"' if path in props else ''
            manifest.append(f'<item id="{key}" href="{path}" media-type="{mime}"{prop}/>')
            digest.update(path.encode() + b'\0' + hashlib.sha256(raw).digest())
        spine = ''.join(f'<itemref idref="{doc}"/>' for doc in self.sections)
        package = f'''{XML}
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="book-id">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:identifier id="book-id">urn:sha256:{digest.hexdigest()}</dc:identifier>
    <dc:title>{TITLE}</dc:title>
    <dc:language>en</dc:language>
    <dc:creator>Generix Handbook contributors</dc:creator>
    <dc:date>{self.date}</dc:date>
    <meta property="dcterms:modified">{self.date}T00:00:00Z</meta>
  </metadata>
  <manifest>{''.join(manifest)}</manifest>
  <spine>{spine}</spine>
</package>'''
        container = f'''{XML}
<container xmlns="urn:oasis:names:tc:opendocument:xmlns:container" version="1.0">
  <rootfiles><rootfile full-path="book/package.opf" media-type="application/oebps-package+xml"/></rootfiles>
</container>'''
        dest = self.out / 'Generix-Handbook.epub'
        # OCF requires the mimetype entry first, uncompressed, with no extras.
        # Fixed timestamps and permissions keep rebuilds deterministic.
        with zipfile.ZipFile(dest.with_suffix('.epub.tmp'), 'w') as z:
            def add(path, body, compression=zipfile.ZIP_DEFLATED):
                info = zipfile.ZipInfo(path)
                info.create_system = 3
                info.external_attr = 0o100644 << 16
                z.writestr(info, body, compress_type=compression, compresslevel=9)
            add('mimetype', 'application/epub+zip', zipfile.ZIP_STORED)
            add('META-INF/container.xml', container)
            add('book/package.opf', package)
            for name, data in contents.items():
                add('book/' + name, data)
        dest.with_suffix('.epub.tmp').replace(dest)
        print(dest)

    def print_html(self):
        # A named page carries the chapter title even over long code listings.
        rules = []
        for i, (doc, (name, _)) in enumerate(self.sections.items()):
            header = json.dumps(name, ensure_ascii=False).replace('<', '\\3c ')
            rules.append(f'section#{doc} {{ page: part{i} }}')
            if doc != 'cover':
                rules.append(f'@page part{i} {{ @top-right {{ content: {header} }} }}')
        html = ('<!DOCTYPE html><html lang="en"><meta charset="utf-8">'
                '<meta name="referrer" content="no-referrer">'
                f'<title>{TITLE}</title><style>' + STYLE.read_text(encoding='utf-8') + '\n'
                + STYLE.with_name('print.css').read_text(encoding='utf-8')
                + '\n'.join(rules) + '</style><body><main>'
                + '\n'.join(body for _, body in self.sections.values()) + '</main></body></html>')
        dest = self.out / 'reading.html'
        dest.write_text(html, encoding='utf-8')
        print(dest)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('format', choices=['epub', 'print'])
    parser.add_argument('--edition', type=Path, default=Path('examples'))
    parser.add_argument('--out', type=Path, default=Path('build'))
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    reading = Reading(args.edition, args.out, args.format == 'epub')
    reading.reading_order()
    if reading.epub:
        reading.package()
    else:
        reading.print_html()


if __name__ == '__main__':
    main()
