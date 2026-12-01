#!/usr/bin/env python3
"""Read-only source-to-place verification. Requires Python 3.9 or later."""
import argparse
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


ROOTS = {
    'server': 'ServerScriptService/GameServer',
    'client': 'StarterPlayer/StarterPlayerScripts/GameClient',
    'shared': 'ReplicatedStorage/Shared',
}
REQUIRED = {
    'ServerScriptService/GameServer/Main': 'Script',
    'StarterPlayer/StarterPlayerScripts/GameClient/Main': 'LocalScript',
    'ReplicatedStorage/Shared/Catalog': 'ModuleScript',
    **{'ServerScriptService/GameServer/' + name: 'ModuleScript' for name in (
        'WorldService', 'EconomyService', 'NPCService', 'MultiplayerService',
        'Integration/Config', 'Integration/Lifecycle', 'Integration/Transport')},
}
SCRIPTS = {'Script', 'LocalScript', 'ModuleScript'}


def text_hash(text):
    # XML normalizes CRLF and CR to LF. Do not ignore any other source changes.
    return hashlib.sha256(text.replace('\r\n', '\n').replace('\r', '\n').encode()).hexdigest()


def expected_scripts(project):
    scripts = {}
    for location, target in ROOTS.items():
        root = project / 'src' / location
        for path in sorted(root.rglob('*')):
            if not path.is_file() or path.suffix not in ('.lua', '.luau'):
                continue
            parts = list(path.relative_to(root).parts)
            leaf = path.stem
            kind = 'ModuleScript'
            for suffix, cls in (('.server', 'Script'), ('.client', 'LocalScript')):
                if leaf.endswith(suffix):
                    leaf, kind = leaf[:-len(suffix)], cls
                    break
            parts = parts[:-1] if leaf == 'init' else parts[:-1] + [leaf]
            key = '/'.join([target] + parts)
            if key in scripts:
                raise ValueError('duplicate expected mapping: ' + key)
            scripts[key] = (kind, text_hash(path.read_text(encoding='utf8')))
    return scripts


def check(project, place):
    expected = expected_scripts(project)
    xml = ET.parse(place)
    actual, errors, release_blocks = {}, [], []

    def visit(item, prefix):
        props = item.find('Properties')
        fields = {field.get('name'): field.text or '' for field in props} if props is not None else {}
        name = fields.get('Name', item.get('class', ''))
        key = '/'.join(prefix + [name])
        cls = item.get('class')
        if cls in SCRIPTS:
            if key in actual:
                errors.append('Duplicate script: ' + key)
            if 'Source' not in fields:
                errors.append('Missing readable Source: ' + key)
            actual[key] = (cls, text_hash(fields.get('Source', '')))
            # A published build must not contain known test services or the fake-wallet UI fallback.
            if (name in {'Fixtures', 'ScratchClient', 'ScratchProbe', 'DevTests', 'RunTests'}
                    or 'ScratchHarness' in prefix or 'fakes' in prefix):
                release_blocks.append('Test-only script is mapped: ' + key)
        for child in item.findall('Item'):
            visit(child, prefix + [name])

    for item in xml.getroot().findall('Item'):
        visit(item, [])
    for key, cls in REQUIRED.items():
        if key not in actual or actual[key][0] != cls:
            errors.append('Required mapping is absent or has the wrong class: ' + key)
    for key in sorted(expected.keys() | actual.keys()):
        if key not in expected:
            errors.append('Unexpected compiled script: ' + key)
        elif key not in actual:
            errors.append('Source script missing from place: ' + key)
        elif expected[key] != actual[key]:
            errors.append('Source or class differs: ' + key)
    return {
        'schema': 1, 'source_scripts': len(expected), 'place_scripts': len(actual),
        'class_counts': {c: sum(v[0] == c for v in actual.values()) for c in sorted(SCRIPTS)},
        'build_mapping': 'FAIL' if errors else 'PASS', 'mapping_errors': errors,
        'fixture_exclusion': 'FAIL' if release_blocks else 'PASS', 'fixture_findings': release_blocks,
        'place_sha256': hashlib.sha256(place.read_bytes()).hexdigest(),
        'scope': 'Source identity, required script classes and known fixture names only. Not a runtime or publication test.',
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('project', type=Path, help='Rojo source root of the game under test')
    parser.add_argument('place', type=Path, help='XML place from the same source')
    args = parser.parse_args()
    result = check(args.project, args.place)
    print(json.dumps(result, indent=2))
    return 1 if result['mapping_errors'] or result['fixture_findings'] else 0


if __name__ == '__main__':
    sys.exit(main())
