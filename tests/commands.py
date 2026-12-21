"""Exercise fail-closed inventory checks with edits to the pinned source in memory."""
from importlib.util import module_from_spec, spec_from_file_location
from unittest.mock import patch

spec = spec_from_file_location('declarations', 'src/commands.py')
commands = module_from_spec(spec)
spec.loader.exec_module(commands)
read = commands.blob

for source, addition, expected in [
        ('Makefile', 'install tool /usr/local/bin/lilac-new-tool', 'Installed host tools'),
        ('lisp/ctl.lisp', '          (:extra (%ctl-parse-extra args))', 'Control dispatch'),
        ('lisp/world-commands.lisp', '    (:extra 0 1)', 'World grammar'),
        ('lisp/pkg-commands.lisp', '    (:extra 1 1)', 'Package grammar')]:
    def changed(repo, path):
        return read(repo, path) + ([addition] if repo == 'lilac-os' and path == source else [])

    with patch.object(commands, 'blob', changed):
        try:
            list(commands.world())
        except ValueError as err:
            assert expected in str(err), str(err)
        else:
            raise AssertionError('Undetected change to ' + source)
print('PASS new install and control, world and package dispatch drift')
