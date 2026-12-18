"""Check the two client launchers against the private headless desktop."""
import json
import os
from pathlib import Path
import subprocess
import sys


def run(name, *options, request=None):
    scripts = Path(os.environ['GENERIX_DIR']) / 'scripts'
    executable = scripts / name
    line = None if not request else json.dumps(request) + '\n'
    return json.loads(subprocess.run([sys.executable, executable, *options], input=line,
                                     check=True, capture_output=True, text=True, timeout=12).stdout)


def main(profile, pid):
    root = Path(profile)
    assert root.name.startswith("handbook-status-")
    assert root.stat().st_uid == os.geteuid() and root.stat().st_mode & 0o077 == 0
    base = root / 'run/generix'
    bus, workbench = (base / f'{name}-mcp.sock' for name in ['generix', 'workbench'])
    assert bus.is_socket() and workbench.is_socket()
    system = run('generix-mcp', '--socket', bus, '--status')
    reply = run('generix-workbench-mcp', '--mode', 'attach', '--socket', workbench,
                request={'jsonrpc': '2.0', 'id': 41, 'method': 'tools/call',
                         'params': {'name': 'wb_status', 'arguments': {}}})
    assert reply['id'] == 41 and not reply['result']['isError']
    status = json.loads(reply['result']['content'][0]['text'])
    assert status['socket_path'] == str(workbench)
    assert status['server_pid'] == system['server_pid'] == int(pid)
    print('[PASS] Both client launchers reached the desktop that opened Workbench.')


if __name__ == '__main__':
    main(*sys.argv[1:])
