"""Check the Handbook subtree that LILAC OS will copy into a generation."""
import argparse
import json
from pathlib import Path

from reading import fig_name


def inspect_stage(edition, root):
    book = (edition / 'handbook.json').read_bytes()
    images = {fig_name(i['name']) for p in json.loads(book)['pages']
              for group in p['figures'] for i in group['images']}
    expected = {Path('edition') / name: edition / name for name in images}
    expected[Path('edition/handbook.json')] = edition / 'handbook.json'
    if root.is_symlink() or not root.is_dir():
        raise ValueError(f'Expected a staged Handbook directory at {root}')

    # The builder copies handbook/ as a whole. Check for leftovers even
    # outside edition/, without following links or opening unknown files.
    actual = set()
    pending = [root]
    while pending:
        for entry in pending.pop().iterdir():
            relative = entry.relative_to(root)
            if entry.is_symlink():
                raise ValueError(f'Symlink in staged handbook: {relative}')
            if entry.is_dir():
                pending.append(entry)
            elif not entry.is_file():
                raise ValueError(f'Unexpected file type in staged handbook: {relative}')
            else:
                actual.add(relative)

    errors = []
    for extra in sorted(actual - expected.keys()):
        errors.append(f'Extra file: {extra}')
    for missing in sorted(expected.keys() - actual):
        errors.append(f'Missing file: {missing}')
    for name in sorted(actual & expected.keys()):
        if (root / name).read_bytes() != expected[name].read_bytes():
            errors.append(f'Different contents: {name}')
    if errors:
        raise ValueError('\n'.join(errors))
    print(f'Staged handbook matches {edition} including all {len(images)} figures.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('edition', type=Path, help='published examples or a preview directory')
    parser.add_argument('handbook', type=Path, help='the handbook/ directory inside Generix or a generation')
    args = parser.parse_args()
    try:
        inspect_stage(args.edition, args.handbook)
    except (OSError, ValueError, KeyError, TypeError) as error:
        raise SystemExit(str(error))
