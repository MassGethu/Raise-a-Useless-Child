#!/usr/bin/env python3
"""Generate a local-only Studio fixture manifest from the exact Rojo XML build."""
import hashlib
import json
import pathlib
import sys
import xml.etree.ElementTree as ET

source = pathlib.Path(sys.argv[1])
output = pathlib.Path(sys.argv[2])
count = 0

def node(item):
    global count
    props = item.find('Properties')
    result = {'class': item.attrib['class'], 'name': props.find("string[@name='Name']").text,
              'children': [node(child) for child in item.findall('Item')]}
    code = next((p for p in props if p.attrib.get('name') == 'Source'), None)
    if code is not None:
        result['source'] = code.text or ''
        result['sha256'] = hashlib.sha256(result['source'].encode()).hexdigest()
        count += 1
    return result

manifest = {'buildSha256': hashlib.sha256(source.read_bytes()).hexdigest(),
            'roots': [node(item) for item in ET.parse(source).getroot().findall('Item')]}
manifest['sourceCount'] = count
output.write_text(json.dumps(manifest))
print(f'{count} scripts; build SHA256 {manifest["buildSha256"]}')
