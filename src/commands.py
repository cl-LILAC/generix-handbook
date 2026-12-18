"""Build a small declaration index without loading any companion project.

The descriptions are reviewed text. Membership, spelling, options and source
locations come from named Git blobs. Reject unknown commands so a new declaration
gets a human description instead of disappearing from successive editions.
"""
import argparse
import difflib
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / 'command-lines.sexp'
PINS = dict(re.findall(r':([a-z0-9-]+) "([0-9a-f]{40})"',
                       (ROOT / 'src/snapshot.lisp').read_text(encoding='utf-8')))

CONTROL = {
    'activity': 'Read one report from the local activity socket.',
    'buf-list': 'Show buffer IDs, revisions, dirty flags and paths from the welcome message.',
    'buf-open': 'Ask the daemon for a buffer snapshot.',
    'config': 'Inspect or change SIDE2 configuration.',
    'connect': 'Enter the connection handler before the ordinary control handshake.',
    'doctor': 'Check the client environment and socket setup.',
    'fleet': 'List peers or request that a peer reconnect.',
    'hook-install': 'Install a reporting hook in an agent harness. Inspect the dry run first.',
    'interrupt': 'Request an interrupt for a terminal session.',
    'mcp': 'Run the SIDE2 agent tool server.',
    'mcp-install': 'Configure an agent harness to run the MCP server. Inspect the dry run first.',
    'mesh': 'Manage peers, invitations and release exchange.',
    'read': 'Read terminal output by session ID.',
    'recover-sessions': 'Inspect or attempt recovery of terminal sessions. Check the status option first.',
    'register-session': 'Associate a harness and its external ID with a session.',
    'release': 'Manage SIDE2 software releases.',
    'report-agent': 'Report the state of an agent associated with a terminal.',
    'run': 'Launch work in a space.',
    'send': 'Send text to a terminal session. The foreground program can act on it.',
    'shell': 'List, add, name or close shells in the workspace.',
    'space': 'List, create or remove spaces.',
    'status': 'Report daemon identity, object counts and layout revision.',
    'tab': 'List, create or close tabs.',
    'term-list': 'Read session ID, grid size and liveness from the welcome message.',
    'term-new': 'Create a terminal session and print its ID.',
    'term-rename': 'Name a terminal by session ID. Its tab title is a separate property.',
    'token': 'Manage access tokens and their scopes.',
    'updater': 'Forward the remaining arguments to the updater entry point.',
    'wait': 'Wait on a session with a timeout.',
    'ws-serve': 'Run the phone WebSocket service.',
}
WORLD = {
    'status': 'Read the host report for the caller’s desktop generation.',
    'list': 'List installed desktop generations.',
    'inventory': 'Assemble the desktop, fork and OS information used by Epoch.',
    'fork': 'Request a writable copy of a base generation.',
    'discard': 'Set aside the working copy. Requires explicit confirmation.',
    'save': 'Build a child of the specified or inferred base. The child ID is a separate choice.',
    'verify': 'Check the integrity of the selected desktop.',
    'epoch': 'Read the provenance of a desktop and its OS link.',
    'trial': 'Select a desktop for a trial at login.',
    'confirm': 'Confirm the running desktop trial.',
    'rollback': 'Request a return to an earlier desktop.',
    'pull': 'Import a desktop from a registry.',
    'publish': 'Publish a desktop to a registry. Requires an explicit channel.',
}
SHELL = {
    'true': 'Return status zero.', ':': 'Return status zero.', 'false': 'Return status one.',
    'echo': 'Print arguments as text.', 'printf': 'Print arguments with a format string.',
    'pwd': 'Print the directory recorded by this shell.',
    'cd': 'Change directory and remember the previous directory in OLDPWD.',
    'export': 'Pass variables into the environment of child processes.',
    'unset': 'Remove variables, or functions with -f.',
    'local': 'Create a local variable in the current scope.',
    'alias': 'List, inspect or define aliases.', 'unalias': 'Remove aliases.',
    'exit': 'Leave the shell.', 'return': 'Return from a function or sourced script.',
    'break': 'Leave a loop.', 'continue': 'Skip to the next loop iteration.',
    'shift': 'Drop leading positional parameters.',
    'set': 'Set options such as pipefail or replace positional parameters.',
    'test': 'Turn a shell test expression into an exit status.',
    '[': 'Evaluate a shell test. A separate closing ] argument is required.',
    'rehash': 'Invalidate and rebuild the executable path cache.',
    'type': 'Check aliases, functions, builtins and then PATH.',
    'which': 'Look for an executable on PATH.',
    'eval': 'Join the arguments with spaces and evaluate the result as shell code.',
    'source': 'Read a trusted glish script in this shell.',
    '.': 'Use the same implementation as source.',
    'bash-source': 'Run Bash and import changes to the exported environment and directory.',
    'jobs': 'Reap completed jobs and list jobs known to this shell.',
    'fg': 'Continue a job in the foreground.', 'bg': 'Continue a job in the background.',
    'wait': 'Wait for jobs known to this shell.',
    'kill': 'Signal a process or job. The default signal is SIGTERM.',
    'history': 'Read the active history store. The default limit is 50.',
}
REGISTRY = {
    'serve': 'Start a registry server.', 'init': 'Initialize a registry and its signing material.',
    'hash-token': 'Hash a token or generate a new one. Treat the input and output as private.',
    'gc': 'Collect unreferenced blobs. Inspect a dry run first.',
    'mcp': 'Serve the registry tools over standard input and output.',
}


def blob(project, name):
    key = project.upper().replace('-', '_') + '_DIR'
    path = os.environ.get(key, ROOT.parent / project)
    return subprocess.check_output(
        ['git', '-C', str(path), 'cat-file', 'blob', PINS[project] + ':' + name],
        encoding='utf-8').splitlines()


def matches(lines, pattern):
    for n, line in enumerate(lines, 1):
        hit = re.match(pattern, line)
        if hit:
            yield (n, *hit.groups())


def require(actual, expected, context):
    if set(actual) != set(expected) or len(actual) != len(set(actual)):
        raise ValueError(f'{context} changed or repeated. Review {sorted(set(actual) ^ set(expected))}')


def controls():
    app = blob('side2d', 'tools/side2_unified.cpp')
    start = app.index('bool is_ctl_subcmd(std::string_view s) {')
    body = ' '.join(app[start+1:app.index('}', start)])
    names = re.findall(r's == "([a-z-]+[a-z0-9-]*)"', body)
    bare = set(names)
    if ' '.join(body.split()) != 'return ' + ' || '.join(f's == "{s}"' for s in names) + ';':
        raise ValueError('Review the SIDE2 dispatch predicate')
    require(names, CONTROL.keys() - {'activity', 'fleet', 'term-rename', 'recover-sessions', 'updater'},
            'Bare SIDE2 command set')
    for text in ('  if (cmd == "ctl") {', '  if (cmd == "updater") {', '  if (is_ctl_subcmd(cmd)) {'):
        if app.count(text) != 1:
            raise ValueError('Review SIDE2 dispatch in the unified binary')
    path = 'tools/side2ctl.cpp'
    rows = list(matches(blob('side2d', path), r'^    (?:} else )?if \(cmd == "([a-z][a-z0-9-]*)"\)'))
    require([name for _, name in rows], CONTROL, 'SIDE2 control handlers')
    for n, verb in rows:
        if verb in bare:
            detail = f'The unified binary also accepts side2d {verb}.'
        elif verb == 'updater':
            detail = 'The unified binary has a separate shortcut for the updater.'
        else:
            detail = f'Keep ctl. The bare name side2d {verb} falls through to the daemon entry point.'
        yield 'cli', 'side2d ctl ' + verb, path, n, CONTROL[verb], detail, 'command-lines'

    # The rescue console has its own entry point. It never enters side2ctl.
    branch = '  if (cmd == "tui") {'
    if app.count(branch) != 1 or 'side2_tui_main(' not in '\n'.join(
            app[app.index(branch):app.index(branch)+7]):
        raise ValueError('Review the SIDE2 console dispatch')
    console = '\n'.join(blob('side2d', 'tools/tui.cpp')).split('int side2_tui_main(')[1]
    require(re.findall(r'a == "([^"]+)"', console),
            '-h --help --socket --host --session --no-resize --readonly --read-only --no-sidebar --ascii'.split(),
            'SIDE2 console options')
    yield ('cli', 'side2d tui', 'tools/side2_unified.cpp', app.index(branch)+1,
           'Open the console. A failed peer selection can attach locally. Even a read-only attachment can change server state.',
           '[--socket PATH] [--readonly] [--no-resize] [--session ID]', 'rescue')


def world():
    path = 'lisp/world-commands.lisp'
    lines = blob('lilac-os', path)
    rows = list(matches(lines, r"^\s+'?\(?\(:([a-z-]+) ([01]) ([01])((?: :[a-z0-9-]+)*)\)+$"))
    require([row[1] for row in rows], WORLD, 'World grammar')
    first = lines.index('      (ecase sub') + 1
    last = next(i for i in range(first, len(lines)) if lines[i].startswith('(defun '))
    arms = [v for _, terms in matches(lines[first:last], r'^        \(\(?((?::[a-z-]+ ?)+)\)?')
            for v in re.findall(':[a-z-]+', terms)]
    require(arms, [':' + key for key in WORLD], 'World dispatch')
    for n, verb, low, high, keys in rows:
        args = {('0', '0'): [], ('0', '1'): ['[ID]'], ('1', '1'): ['ID']}[(low, high)]
        for opt in keys.split():
            name = opt[1:]
            option = '--' + name + ('' if name in ('yes', 'no-latest') else ' VALUE')
            required = (verb, name) in [('publish', 'channel'), ('discard', 'yes')]
            args.append(option if required else '[' + option + ']')
        yield ('cli', 'lilac-ctl world ' + verb, path, n, WORLD[verb],
               ' '.join(args) or 'No command-specific arguments.', 'lilac-ctl')

    path = 'lisp/build-cli.lisp'
    lines = blob('lilac-os', path)
    verbs = list(matches(lines, r'^      \(\(string/?= first-arg "([a-z]+)"\)'))
    require([verb for _, verb in verbs], ['desktop', 'publish'], 'Builder dispatch')
    # PUBLISH has a separate option loop. For example --registry is an
    # alias for --push there, but the DESKTOP loop rejects it.
    publish, desktop = '\n'.join(lines).split('(defun parse-build-cli-args')
    common = ('-h --help --sexp --no-latest --no-abi-requires --push --id --channel '
              '--signing-key --registries-config --description --abi-glibc --abi-wlroots')
    for source, extra, verb in [
            (publish, '--registry --slot --arch', 'publish'),
            (desktop, '--plan --install --activate --trial --no-trial --set-known-good --rebuild-shims '
                      '-o --output --generix-dir --lilac-os-dir --side2-bin --sameboy-lib --generations-root',
             'desktop')]:
        require(re.findall(r'\(string= tok "([^"]+)"', source), (common+' '+extra).split(),
                'Builder options for ' + verb)
    for n, verb in verbs:
        if verb == 'desktop':
            summary = 'Plan or build a desktop generation. The first system install can also select it for login.'
            detail = 'Select --plan, --output PATH, --install or --push REGISTRY. Start with --plan alone.'
        else:
            summary = 'Publish an existing bundle to a registry. This can change the latest version.'
            detail = 'BUNDLE --push REGISTRY --id ID [--channel CHANNEL] [--no-latest]'
        yield 'cli', 'lilac-build ' + verb, path, n, summary, detail, 'builder'


def registry():
    path = 'lisp/cli.lisp'
    lines = blob('herbarium', path)
    rows = list(matches(lines, r'^      \(\(string= cmd "([a-z][a-z-]*)"\)$'))
    require([verb for _, verb in rows], REGISTRY, 'Registry verbs')
    for n, verb in rows:
        help_line = next(line for line in lines if f'stream "  {verb} ' in line)
        suffix = help_line.split(f'  {verb} ', 1)[1].split('~%')[0]
        if verb == 'init':
            suffix += ' ' + lines[lines.index(help_line)+1].split('"')[1].split('~%')[0].strip()
        yield 'cli', 'herbariumd ' + verb, path, n, REGISTRY[verb], suffix, 'herbarium'


def shortcuts():
    path = 'lisp/main.lisp'
    lines = blob('lilac-init', path)
    rows = list(matches(lines, r'^    \(\(string-equal arg "([a-z-]+)"\)\s+\'\(:id 1 :op (:[a-z-]+) :args (.*)\)\)$'))
    require([v for _, v, *_ in rows],
            ['ping', 'list', 'faults', 'logs', 'generations', 'reload', 'poweroff', 'reboot', 'halt', 'stop'],
            'Supervisor shortcuts')
    for n, verb, op, args in rows:
        detail = 'Request ' + op + (' ' + args if args != 'nil' else '')
        yield ('cli', 'cl-init --ctl SOCKET ' + verb, path, n,
               'Supervisor shortcut. SOCKET stands for a path. Check the supervisor and scope before use.',
               detail, 'lilac-ctl')


def shell():
    path = 'lisp/builtins.lisp'
    rows = list(matches(blob('glish', path), r'^\(define-builtin "([^"]+)" '))
    require([verb for _, verb in rows], SHELL, 'glish builtins')
    for n, verb in rows:
        yield 'glish', verb, path, n, SHELL[verb], 'glish builtin', 'glish'
    path = 'lisp/side2.lisp'
    lines = blob('glish', path)
    entries = list(matches(lines, r'^\(defcmd ([a-z0-9-]+) '))
    require([verb for _, verb in entries], ['side2-status', 'side2-spaces', 'side2-sessions', 'side2-read'],
            'Optional glish commands')
    for n, verb in entries:
        doc = next(s.strip()[1:-1] for s in lines[n:n+9] if re.fullmatch(r'  "[^"]+"', s))
        yield 'glish', verb, path, n, doc, 'Optional glish/side2 command', 'glish'


def quote(text):
    if any(ord(c) < 32 for c in text):
        raise ValueError('Unexpected control character')
    return '"' + text.replace('\\', '\\\\').replace('"', '\\"') + '"'


def render():
    out = [';; Generated from pinned Git blobs by make refresh-commands.', '(:version 1 :groups (']
    for repo, extractor in [('glish', shell), ('herbarium', registry), ('lilac-init', shortcuts),
                            ('lilac-os', world), ('side2d', controls)]:
        out.append(f' (:{repo} "{PINS[repo]}"')
        for kind, name, path, n, doc, detail, guide in sorted(extractor()):
            out.append(f'  ({quote(kind)} {quote(name)} {quote(repo+"/"+path)} {n} '
                       f'{quote(doc)} {quote(detail)} {quote(guide)})')
        out.append(' )')
    return '\n'.join(out + ['))', ''])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    text = render()
    if parser.parse_args().write:
        INDEX.write_text(text, encoding='utf-8')
    actual = INDEX.read_text(encoding='utf-8')
    if actual != text:
        sys.stderr.writelines(difflib.unified_diff(actual.splitlines(True), text.splitlines(True)))
        raise SystemExit('Run make refresh-commands and review the diff.')
    print('Companion command declarations match all five pinned repositories.')


if __name__ == '__main__':
    main()
