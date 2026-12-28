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
    'buf-list': 'List editor buffers. The headless daemon returns an empty list.',
    'buf-open': 'Ask for a legacy editor buffer. The headless daemon rejects this operation.',
    'config': 'Inspect or change SIDE2 configuration.',
    'connect': 'Enter the connection handler before the ordinary control handshake.',
    'doctor': 'Report listeners, recovery, credential lifetimes and trusted peer counts.',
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
    'stats': 'Query daemon.stats over the WebSocket v2 Unix socket and print JSON metrics.',
    'status': 'Report daemon identity, object counts and layout revision.',
    'tab': 'List, create or close tabs.',
    'term-list': 'Read session ID, grid size and liveness from the welcome message.',
    'term-new': 'Create a terminal session and print its ID.',
    'term-rename': 'Name a terminal by session ID. Its tab title is a separate property.',
    'token': 'Manage access tokens and their scopes.',
    'updater': 'Forward the remaining arguments to the updater entry point.',
    'wait': 'Wait on a session with a timeout.',
    'ws-serve': 'Retired Phone Protocol v1 WebSocket bridge (returns an unsupported notice).',
}
WORLD = {
    'status': 'Read the host report for the caller’s desktop generation.',
    'list': 'List installed desktop generations.',
    'remote-list': 'Inspect the desktop registry and signed host recommendations.',
    'fetch-host': 'Fetch the matching host release for review before approval.',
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
    'generix-eval': 'Evaluate a Common Lisp form in the live Generix desktop or sandbox over generix-mcp.sock.',
    'generix-repl': 'Start an interactive Lisp sub-REPL connected to Generix over generix-mcp.sock.',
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
    app = blob('side2d', 'rust/crates/side2d/src/main.rs')
    start = app.index('fn is_ctl_subcmd(s: &str) -> bool {')
    end = next(i for i in range(start + 1, len(app)) if app[i] == '}')
    body = ' '.join(app[start + 1:end])
    names = re.findall(r'"([a-z][a-z0-9-]*)"', body)
    bare = set(names)
    require(names, CONTROL.keys() - {'fleet', 'term-rename', 'updater', 'ws-serve'},
            'Bare SIDE2 command set')
    for text in ('Some("ctl") =>', 'Some("updater") =>', 'Some(sub) if is_ctl_subcmd(sub) =>'):
        if sum(1 for line in app if text in line) != 1:
            raise ValueError('Review SIDE2 dispatch in the unified binary')
    path = 'rust/crates/side2-cli/src/ctl.rs'
    ctl_lines = blob('side2d', path)
    rows = []
    for n, line in enumerate(ctl_lines, 1):
        if n < 995:
            continue
        m = re.match(r'^        "([a-z][a-z0-9-]*)" =>', line)
        if m:
            rows.append((n, m.group(1)))
        elif line == '    if cmd == "connect" {':
            rows.append((n, 'connect'))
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
    tui_lines = [i for i, l in enumerate(app, 1) if 'Some("tui") =>' in l]
    if len(tui_lines) != 1 or 'run_tui_main(' not in app[tui_lines[0] - 1]:
        raise ValueError('Review the SIDE2 console dispatch')
    console = '\n'.join(blob('side2d', 'rust/crates/side2-cli/src/tui.rs')).split('fn run_tui_inner(')[1].split('let mut cli =')[0]
    require(re.findall(r'"(-[a-zA-Z0-9-]+)"', console),
            '-h --help --tui --socket --host --session --readonly -r --no-resize --ascii'.split(),
            'SIDE2 console options')
    yield ('cli', 'side2d tui', 'rust/crates/side2d/src/main.rs', tui_lines[0],
           'Open the console. Fails closed before attaching if --host is unknown. Even a read-only attachment can change server state.',
           '[--socket PATH] [--readonly] [--no-resize] [--session ID]', 'rescue')


# Index the dispatch rather than copying the usage banner. Replica is
# dispatched before PARSE-CTL-ARGS and the world/pkg grammars are separate.
CTL = {
    'status': ('host-tools', 'Read a system summary.'),
    'services': ('services', 'List services in one supervisor.'),
    'service': ('services', 'start|stop|restart|inspect NAME'),
    'reload': ('service-manifests', '[--path PATH] [--dir DIR]'),
    'import-unit': ('service-manifests', 'Preview a unit conversion before --write.'),
    'faults': ('recovery', 'List pending faults.'),
    'fault': ('recovery', 'resolve ID RESTART'),
    'logs': ('logs', '[--limit N] [--source S] [--level L] [--subsystem S] [--contains TEXT]'),
    'log-submit': ('logs', 'Submit LEVEL SUBSYSTEM MESSAGE.'),
    'world': ('lilac-ctl', 'Inspect, build or select a desktop world.'),
    'pkg': ('packages', 'Manage application packages independently of the base desktop.'),
    'gen': ('generations', 'Legacy slot administration. Prefer world for desktops.'),
    'os': ('install-hooks', 'list|create|activate|confirm|rollback|delete|prune'),
    'host': ('packages', 'status|list|pull|stage — inspect and stage standalone headless host releases.'),
    'status-display': ('host-tools', 'Render headless LILAC OS status on framebuffer, ANSI console, or read-only HTTP/JSON.'),
    'swap': ('install-hooks', 'Manage one pre-provisioned swap file across OS roots.'),
    'mounts': ('host-tools', 'List mounts.'),
    'net': ('host-tools', 'status|links|routes|dns|up|down|dhcp|set-dns'),
    'providers': ('host-tools', 'List available host providers.'),
    'power': ('host-tools', 'Inspect power state, inhibitors and policy before requesting sleep.'),
    'audio': ('host-tools', 'status|volume|mute|default'),
    'guest': ('guests', 'list|tiers|plan|run'),
    'auth': ('login-helpers', 'status|login|revoke'),
    'do': ('login-helpers', 'Run an authorized command with an explicit environment.'),
    'session': ('login', 'list|status|login|logout|lock|unlock'),
    'greeter': ('login-helpers', '[--seat S] [--vt N] [--once] [-- COMMAND ...]'),
}
TOOLS = {
    'lilac-ctl': ('lisp/ctl.lisp', '(defun parse-ctl-args ', 'lilac-ctl', 'Route a request to its provider.'),
    'lilac-logd': ('lisp/logd.lisp', '(defun lilac-logd-cli-main ', 'logs', 'Collect and query structured logs.'),
    'lilac-hostd': ('lisp/hostd.lisp', '(defun lilac-hostd-cli-main ', 'host-tools', 'Serve policy-checked host requests.'),
    'lilac-install': ('lisp/install.lisp', '(defun lilac-install-cli-main ', 'install-hooks', 'Plan a disk layout before any destructive install.'),
    'lilac-build': ('lisp/build-cli.lisp', '(defun parse-build-cli-args ', 'builder', 'Plan and build distribution artifacts.'),
    'lilac-splash': ('splash/console.lisp', '(defun main ', 'login-helpers', 'Draw the console greeter.'),
    'lilac-auth': ('c/lilac_auth.c', 'int main(', 'login-helpers', 'Verify one PAM login for the daemon.'),
    'lilac-approve': ('c/lilac_approve.c', 'int main(', 'login-helpers', 'Request consent for one operation on VT12.'),
    'lilac-sync-kernel': ('scripts/lilac-sync-kernel', 'usage()', 'install-hooks', 'Refresh boot files on the EFI partition.'),
    'lilac-pre-upgrade-snapshot': ('scripts/lilac-pre-upgrade-snapshot', 'usage()', 'install-hooks', 'Preserve a Btrfs snapshot before package changes.'),
    'lilac-release': ('scripts/lilac-release', 'def main(', 'packages', 'Coordinate a release from pinned source trees.'),
}
INIT = {
    'cl-init': ('lisp/main.lisp', '(defun cl-init-cli-main ', 'pid1', 'Supervise services or send a control request.'),
    'lilac-spawn': ('c/lilac_spawn.c', 'int main(', 'boot-helpers', 'Prepare the process environment before exec.'),
    'lilac-switch-root': ('c/lilac_switch_root.c', 'int main(', 'boot-helpers', 'Hand PID 1 to the installed root.'),
}


def utilities(repo, names):
    for name, (path, marker, guide, description) in names.items():
        n, = [i for i, line in enumerate(blob(repo, path), 1) if line.startswith(marker)]
        yield 'cli', name, path, n, description, 'See the manual for options and scope.', guide


SUBCOMMANDS = {
    'gen': 'list activate rollback confirm install remote-list pull promote gc',
    'net': 'status links routes dns up down dhcp set-dns',
    'os': 'list create activate confirm rollback delete prune',
    'power': ('poweroff reboot halt stop status backlight profile suspend hibernate '
              'hybrid-sleep freeze inhibitors inhibit release policy event'),
    'audio': 'status volume mute default',
    'guest': 'list tiers plan run',
    'auth': 'status login revoke',
    'session': 'list status profiles login logout lock unlock',
}


def subcommands(lines):
    """Index the top-level CASE arms only. Fail if a parser changes shape."""
    for family, expected in SUBCOMMANDS.items():
        first = lines.index(f'(defun %ctl-parse-{family} (rest base)')
        stop = next(i for i in range(first+1, len(lines)) if lines[i].startswith('(defun '))
        indent = 12 if family == 'net' else 6
        arms = [(i+1, verb) for i in range(first, stop)
                if lines[i].startswith((' '*indent+'(:', ' '*indent+'((:'))
                for verb in re.findall(r':([a-z-]+)', lines[i].split(')')[0])]
        require([verb for _, verb in arms], expected.split(), family + ' dispatch')
        for n, verb in arms:
            yield family, verb, n
    n, = [i for i, line in enumerate(lines, 1) if "(member action '(:" in line]
    actions = re.findall(r':([a-z-]+)', lines[n-1].split(')')[0])
    require(actions, ['start', 'stop', 'restart', 'inspect'], 'Service actions')
    for action in actions:
        yield 'service', action, n
    yield 'fault', 'resolve', lines.index('                 (string-equal (first args) "resolve"))') + 1


def host_commands():
    yield from utilities('lilac-os', TOOLS)
    installed = set(re.findall(r'/usr/local/(?:bin|libexec)/(lilac-[a-z-]+)\b',
                               '\n'.join(blob('lilac-os', 'Makefile'))))
    require(installed, (TOOLS.keys() - {'lilac-release'}) | {'lilac-spawn'}, 'Installed host tools')
    path = 'lisp/ctl.lisp'
    lines = blob('lilac-os', path)
    rows = list(matches(lines, r'^          \(:([a-z-]+) +\(%ctl-parse-'))
    require([name for _, name in rows], CTL, 'Control dispatch')
    for n, verb in rows:
        guide, detail = CTL[verb]
        yield 'cli', 'lilac-ctl ' + verb, path, n, detail, 'Put global flags before the command.', guide
    for family, verb, n in subcommands(lines):
        guide, detail = CTL[family]
        yield ('cli', f'lilac-ctl {family} {verb}', path, n, detail,
               'Put global flags before the command. Check the manual before changing state.', guide)
    swap = {
        'status': 'Compare active swap with the shared boot choice.',
        'enable': 'Activate existing swap and remember that choice for future boots.',
        'disable': 'Disable future activation. Leave live swap alone.',
        'activate': 'Activate only if the administrator enabled this swap area.',
    }
    start = lines.index('(defun %ctl-parse-swap (rest base argv)')
    stop = lines.index('(defun parse-ctl-args (argv)')
    n, = [i for i in range(start, stop) if '(find (first args)' in lines[i]]
    verbs = re.findall(r':([a-z-]+)', lines[n].split(':test')[0])
    require(verbs, swap, 'Swap dispatch')
    for verb in verbs:
        yield 'cli', 'lilac-ctl swap ' + verb, path, n+1, swap[verb], 'Local administrator only.', 'install-hooks'
    n, = [i for i, line in enumerate(lines, 1) if '(equal "replica" (first effective-args))' in line]
    yield 'cli', 'lilac-ctl replica', path, n, 'Administer private replicas.', 'init|trust|exchange|list', 'transfer'

    path = 'lisp/replica.lisp'
    rows = list(matches(blob('lilac-os', path), r'^      \(\(and \(equal op "([a-z-]+)"'))
    args = {'init': 'NAME', 'trust': 'CARD SHA256', 'exchange': 'UID', 'list': 'No arguments.'}
    require([verb for _, verb in rows], args, 'Replica dispatch')
    for n, verb in rows:
        yield 'cli', 'lilac-ctl replica ' + verb, path, n, 'Administrator only.', args[verb], 'transfer'

    path = 'lisp/pkg-commands.lisp'
    rows = list(matches(blob('lilac-os', path), r"^\s+'?\(?\(:([a-z-]+) ([012]) ([012])((?: :[a-z0-9-]+)*)\)+$"))
    require([row[1] for row in rows],
            'status list remote-list pull install activate rollback mark-unhealthy remove verify fork'.split(),
            'Package grammar')
    for n, verb, low, high, keys in rows:
        args = (['BUNDLE'] if verb == 'install' else ['ID'] if low == '1' else
                ['ID', 'VERSION'] if low == '2' else [])
        if low != high:
            args.append('[VERSION]')
        for opt in keys.split():
            flag = opt in (':activate', ':known-good', ':force', ':no-verify')
            args.append('[--' + opt[1:] + (']' if flag else ' VALUE]'))
        yield ('cli', 'lilac-ctl pkg ' + verb, path, n, 'Application package operation.',
               ' '.join(args), 'packages')


def releases():
    phases = {
        'fixture': 'Exercise a disposable registry with test keys.',
        'preflight': 'Check defaults, candidate identifiers and local artifacts.',
        'publish': 'Publish the verified candidates. Requires explicit authorization.',
        'verify': 'Verify published entries and downloaded proofs.',
    }
    path = 'lisp/build-cli.lisp'
    rows = list(matches(blob('lilac-os', path), r'^ +\(\(string= phase-str "([a-z]+)"\)'))
    require([verb for _, verb in rows], phases, 'Builder release phases')
    for n, verb in rows:
        yield 'cli', 'lilac-build release ' + verb, path, n, phases[verb], '--spec FILE', 'packages'

    path = 'scripts/lilac-release'
    lines = blob('lilac-os', path)
    modes = {
        'init': 'Create a pinned release workspace.',
        'build': 'Build bundles for the selected architectures.',
        'audit': 'Check artifact contents, checksums and architectures.',
        'verify-workers': 'Exercise the worker protocol and timeouts.',
        'rehearse-arm64': 'Test a desktop in a disposable virtual machine.',
    }
    start, = [n for n, line in enumerate(lines) if line.startswith("def build_parser(")]
    for pattern, expected in [(r'^    \w+ = sub\.add_parser\("([a-z0-9-]+)"', modes),
                              (r'^        \("([a-z]+)", "', phases)]:
        rows = [(n, verb) for n, verb in matches(lines, pattern) if n > start]
        require([verb for _, verb in rows], expected, 'Release orchestrator')
        for n, verb in rows:
            yield ('cli', 'lilac-release ' + verb, path, n, expected[verb],
                   'DIR followed by phase options. Check --help first.', 'packages')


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
            option = '--' + name + ('' if name in ('yes', 'no-latest', 'unsigned', 'trial') else ' VALUE')
            required = (verb, name) in [('publish', 'channel'), ('discard', 'yes'), ('fetch-host', 'registry'), ('fetch-host', 'sha256')]
            args.append(option if required else '[' + option + ']')
        yield ('cli', 'lilac-ctl world ' + verb, path, n, WORLD[verb],
               ' '.join(args) or 'No command-specific arguments.', 'lilac-ctl')

    yield from host_commands()
    yield from releases()
    path = 'lisp/build-cli.lisp'
    lines = blob('lilac-os', path)
    verbs = list(matches(lines, r'^      \(\((?:and \()?string/?= first-arg "([a-z][a-z-]*)"\)'))
    require([verb for _, verb in verbs],
            ['desktop', 'publish', 'host', 'host-baseline', 'headless-host', 'headless-host-baseline', 'pkg', 'release'],
            'Builder dispatch')
    # PUBLISH has a separate option loop. For example --registry is an
    # alias for --push there, but the DESKTOP loop rejects it.
    publish, desktop = '\n'.join(lines).split('(defun parse-build-cli-args')
    pkg, rest = publish.split('(defun %build-parse-release-args')
    release, publish = rest.split('(defun %build-parse-publish-args')
    publish, host = publish.split('(defun %build-parse-host-args')
    host, baseline = host.split('(defun %build-parse-host-baseline-args')
    for source, flags, verb in [
            (host, '--glish-bin --glish-shim --cl-init-bin --lilac-spawn-bin --adopt', 'host'),
            (baseline, '', 'host-baseline')]:
        require(re.findall(r'\(string= tok "([^"]+)"', source),
                ('-h --help --format ' + flags).split(), 'Builder options for ' + verb)
    require(re.findall(r'\(string= tok "([^"]+)"', pkg),
            ('-h --help --sexp --allow-untagged --allow-dirty --no-latest --source --id --version '
             '--arch --entry-asd --system --systems --reload-mode --check-fn --shim --description '
             '--generix-api --tag --repo-name -o --output --push --registry --channel --signing-key '
             '--lease-id --registries-config').split(), 'Builder package options')
    require(re.findall(r'\(string= tok "([^"]+)"', release),
            '-h --help --spec --registry --registries-config --proof-dir --signing-key --desktop-lease-id --host-lease-id --sexp'.split(),
            'Builder release options')
    common = ('-h --help --sexp --no-latest --no-abi-requires --push --id --channel '
              '--signing-key --lease-id --registries-config --description --abi-glibc --abi-wlroots')
    for source, extra, verb in [
            (publish, '--registry --slot --arch --desktop-id --desktop-sha256', 'publish'),
            (desktop, '--plan --install --activate --trial --no-trial --set-known-good --rebuild-shims '
                      '-o --output --generix-dir --lilac-os-dir --side2-bin --sameboy-lib '
                      '--cadrlet-bin --cadrlet-shim --generations-root',
             'desktop')]:
        require(re.findall(r'\(string= tok "([^"]+)"', source), (common+' '+extra).split(),
                'Builder options for ' + verb)
    for n, verb in verbs:
        extra = {
            'host': ('Pack built host userspace.', 'host-ID OUTPUT.tar.zst [--format 1|2] [--glish-bin FILE --glish-shim FILE] '
                     '[--cl-init-bin FILE --lilac-spawn-bin FILE] [--adopt RELPATH=SHA256 ...]'),
            'host-baseline': ('Record stock files in a staging root.', 'ROOT [--format 1|2]'),
            'headless-host': ('Pack standalone v2 headless host userspace.', 'headless-host-ID OUTPUT.tar.zst'),
            'headless-host-baseline': ('Record v2 stock files in a staged headless root.', 'ROOT [--allow-live-root]'),
            'pkg': ('Build a live application package.', '--source DIR --id ID --version VER [--output PATH]'),
            'release': ('Coordinate releases across architectures.', 'fixture|preflight|publish|verify --spec FILE'),
        }
        if verb in extra:
            yield 'cli', 'lilac-build ' + verb, path, n, *extra[verb], 'packages'
            continue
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
    yield from utilities('lilac-init', INIT)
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
    generix_path = 'lisp/generix.lisp'
    generix_rows = list(matches(blob('glish', generix_path),
                                r'^\(glish\.builtins:define-builtin "([^"]+)"'))
    require([verb for _, verb in rows] + [verb for _, verb in generix_rows], SHELL, 'glish builtins')
    for n, verb in rows:
        yield 'glish', verb, path, n, SHELL[verb], 'glish builtin', 'glish'
    for n, verb in generix_rows:
        yield 'glish', verb, generix_path, n, SHELL[verb], 'glish/generix builtin', 'glish'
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
