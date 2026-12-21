"""Compare a freshly generated EPUB with the source records, then reflow its pages."""
import argparse
import hashlib
import json
import re
import subprocess
import tempfile
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET

HTML = '{http://www.w3.org/1999/xhtml}'
OPF = '{http://www.idpf.org/2007/opf}'
EPUB = Path('build/Generix-Handbook.epub')


def check_archive(data, folder):
    with zipfile.ZipFile(EPUB) as z:
        first = z.infolist()[0]
        assert first.filename == 'mimetype' and first.compress_type == 0 and not first.extra
        assert z.read(first) == b'application/epub+zip' and not z.testzip()
        paths = set(z.namelist())
        assert len(paths) == len(z.namelist())
        package = ET.fromstring(z.read('book/package.opf'))
        items = {i.get('id'): i.get('href') for i in package.iter(OPF + 'item')}
        spine = [items[e.get('idref')] for e in package.iter(OPF + 'itemref')]
        assert paths == {'mimetype', 'META-INF/container.xml', 'book/package.opf'} | {
            'book/' + name for name in items.values()}
        assert [x for x in spine if x.startswith('ch-')] == [
            'ch-' + p['id'] + '.xhtml' for p in data['pages']]
        assert len(spine) == len(set(spine))
        assert [x for x in spine if x.startswith('vol-')] == [
            'vol-' + v['id'] + '.xhtml' for v in data['volumes']]
        pages = {name: ET.fromstring(z.read('book/' + name)) for name in spine + ['nav.xhtml']}
        ids = {}
        for name, tree in pages.items():
            anchors = [e.get('id') for e in tree.iter() if e.get('id')]
            assert len(anchors) == len(set(anchors)), name
            ids[name] = set(anchors)
        for name, tree in pages.items():
            for e in tree.iter():
                assert e.tag not in [HTML + 'script', HTML + 'iframe']
                if e.tag == HTML + 'img':
                    assert e.get('src') in items.values() and e.get('alt'), name
                if e.tag == HTML + 'a':
                    url = e.get('href')
                    if url.startswith('https://github.com/cl-LILAC/'):
                        assert ('/tree/' in url or '/blob/' in url or url.endswith('/generix-handbook'))
                        continue
                    dest, _, frag = url.partition('#')
                    assert dest in pages and frag in ids[dest], (name, url)
        assert [e.get('href').split('#')[0] for e in pages['nav.xhtml'].iter(HTML + 'a')] == spine
        for p in data['pages']:
            name = 'ch-' + p['id'] + '.xhtml'
            tree = pages[name]
            assert tree.find('.//' + HTML + 'h1').text == p['title'], name
            assert [e.get('src') for e in tree.iter(HTML + 'img')] == [
                'figures/' + image['name'] + '.png' for f in p['figures'] for image in f['images']]
            blocks, current = [], None
            numbers = []
            for line in p['lines']:
                if line['kind'] == 'text' and line['parts'] and isinstance(line['parts'][0], str):
                    if match := re.match(r'^(\d+)\. ', line['parts'][0]):
                        numbers.append(match[1])
                if line['kind'] == 'fence':
                    if current is None:
                        current = []
                    else:
                        blocks.append('\n'.join(current))
                        current = None
                if line['kind'] == 'code':
                    current.append(''.join(line['parts']))
                for part in line['parts']:
                    if isinstance(part, dict) and part['kind'] == 'anchor':
                        assert 'ch-' + p['id'] + '--' + part['target'] in ids[name]
            assert [''.join(e.itertext()) for e in tree.iter(HTML + 'pre')] == blocks, name
            assert [e.get('value') for e in tree.iter(HTML + 'li') if e.get('value')] == numbers, name
            warnings = [e for e in tree.iter(HTML + 'p') if e.get('class') == 'alert'
                        and (e.text or '').startswith('Working copy.')]
            assert bool(warnings) == (p['verification'] != 'current'), name
            if p['id'] in data['recordings']:
                observations = [e for e in tree.iter(HTML + 'table') if e.get('class') == 'observation']
                assert len(observations) == 1, name
                assert len(list(observations[0].iter(HTML + 'tr'))) >= 4, name
        for n, f in enumerate(data['files'], 1):
            tree = pages[f'listing-{n:02d}.xhtml']
            assert ''.join(tree.find('.//' + HTML + 'pre').itertext()) == f['text'], f['name']
        assert len(list(pages['shortcuts.xhtml'].iter(HTML + 'tr'))) == len(data['shortcuts']) + 1
        assert len(list(pages['index.xhtml'].iter(HTML + 'li'))) == len(data['catalog'])
        for member in paths:
            assert (folder / member).resolve().is_relative_to(folder.resolve())
        z.extractall(folder)
        print(f'Checked {len(pages)} reading documents, all fragments, figures, example files and listings.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--edition', default='examples', type=Path)
    edition = parser.parse_args().edition
    with tempfile.TemporaryDirectory(dir='build') as tmp:
        folder = Path(tmp)
        subprocess.run(['python3', 'src/reading.py', 'epub', '--edition', edition, '--out', folder],
                       check=True)
        sha = hashlib.sha256(EPUB.read_bytes()).hexdigest()
        assert sha == hashlib.sha256((folder / EPUB.name).read_bytes()).hexdigest(), 'Unstable EPUB'
        check_archive(json.loads((edition / 'handbook.json').read_text()), folder)
        subprocess.run(['node', 'tests/reflow.mjs', folder / 'book'], check=True)
        print('Reproducible EPUB', sha)
