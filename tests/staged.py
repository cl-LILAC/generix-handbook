"""Run the staging check on a small copy with one current and one obsolete image."""
from pathlib import Path
import json
import subprocess
import sys
import tempfile


def check(source, target, *problems):
    result = subprocess.run([sys.executable, '-B', 'src/staged.py', source, target],
                            capture_output=True, text=True, timeout=10)
    assert result.returncode == (1 if problems else 0), result.stderr
    for message in problems:
        assert message in result.stderr, result.stderr


with tempfile.TemporaryDirectory() as path:
    source, target = Path(path) / 'source', Path(path) / 'handbook'
    installed = target / 'edition'
    for root in (source, installed):
        (root / 'figures').mkdir(parents=True)
        (root / 'handbook.json').write_text(json.dumps({
            'pages': [{'figures': [{'images': [{'name': 'clock'}]}]}]}))
        (root / 'figures/clock.png').write_bytes(b'image-A')
    check(source, target)
    (target / 'notes.txt').write_bytes(b'unrelated notes')
    (installed / 'figures/old.png').write_bytes(b'old image')
    (installed / 'figures/clock.png').write_bytes(b'image-B')
    (installed / 'handbook.json').unlink()
    check(source, target, 'Extra file: notes.txt', 'Extra file: edition/figures/old.png',
          'Different contents: edition/figures/clock.png', 'Missing file: edition/handbook.json')
    assert (target / 'notes.txt').read_bytes() == b'unrelated notes'
    (installed / 'figures/old.png').unlink()
    (installed / 'figures/old.png').symlink_to(target)
    check(source, target, 'Symlink in staged handbook: edition/figures/old.png')
print('Staging check distinguished missing, stale, unrelated and linked files without changing them.')
