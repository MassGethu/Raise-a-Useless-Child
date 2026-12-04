#!/usr/bin/env python3
"""Audit readable Script, LocalScript, and ModuleScript sources in two local RBXLX files."""
import argparse
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SCRIPT_CLASSES = {'Script', 'LocalScript', 'ModuleScript'}


def read_place(path):
    tree = ET.parse(path)
    root = tree.getroot()
    if root.tag != 'roblox':
        raise ValueError(f'{path}: not a Roblox XML document')
    result = {}

    def visit(parent, ancestors):
        for item in parent.findall('Item'):
            name = item.findtext("Properties/*[@name='Name']") or item.get('class', '')
            if '/' in name:
                raise ValueError(f'{path}: instance name contains a slash; compare with Studio instead: {name!r}')
            key = '/'.join((*ancestors, name))
            cls = item.get('class')
            if cls in SCRIPT_CLASSES:
                prop = item.find("Properties/*[@name='Source']")
                if prop is None or prop.tag not in {'ProtectedString', 'string'}:
                    raise ValueError(f'{path}: cannot compare source at {key}')
                if key in result:
                    raise ValueError(f'{path}: ambiguous script path: {key}')
                result[key] = (cls, prop.text or '')
            visit(item, (*ancestors, name))

    visit(root, ())
    return result


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('baseline', type=Path)
    ap.add_argument('candidate', type=Path)
    ap.add_argument('--expect', nargs=2, action='append', default=[], metavar=('INSTANCE/PATH', 'SOURCE.lua'),
                    help='Expected new or edited script and its UTF-8 source; repeat for each script.')
    args = ap.parse_args()
    try:
        if args.baseline.resolve() == args.candidate.resolve():
            raise ValueError('Use separate baseline and candidate files.')
        old = read_place(args.baseline)
        new = read_place(args.candidate)
        expected = {}
        for key, src in args.expect:
            if key in expected:
                raise ValueError(f'duplicate expectation: {key}')
            expected[key] = Path(src).read_text(encoding='utf-8-sig')
        issues = []
        for key in sorted(old.keys() | new.keys() | expected.keys()):
            if key not in new:
                issues.append(f'missing: {key}')
            elif key in old and old[key][0] != new[key][0]:
                issues.append(f'script class changed: {key}')
            elif key in expected and new[key][1] != expected[key]:
                issues.append(f'saved source differs from intended source: {key}')
            elif key not in expected and old.get(key) != new[key]:
                issues.append(f'unexpected new or changed script: {key}')
        if issues:
            print('\n'.join(issues), file=sys.stderr)
            return 1
        print(f'PASS: {len(new)} saved script(s); {len(expected)} expected source(s) matched. Geometry and settings not checked.')
        return 0
    except (OSError, UnicodeError, ValueError, ET.ParseError) as exc:
        print(f'Cannot verify: {exc}', file=sys.stderr)
        return 2


if __name__ == '__main__':
    raise SystemExit(main())
