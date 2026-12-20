#!/usr/bin/env python3
"""Exercise portal source lookup with real desktop entries, without starting a stream."""
import os
from pathlib import Path
import runpy
import tempfile

script = Path(__file__).resolve().parents[1] / 'Scripts/share-picker'
with tempfile.TemporaryDirectory() as data:
    os.environ['XDG_DATA_HOME'] = data
    apps = Path(data) / 'applications'
    apps.mkdir()
    (apps / 'test-editor.desktop').write_text(
        '[Desktop Entry]\nType=Application\nName=Test Editor\nExec=/usr/bin/true\n'
        'StartupWMClass=org.example.TestEditor\nIcon=accessories-text-editor\n'
    )
    picker = runpy.run_path(str(script))
    tree = {
        'one': ({'app_id': 'org.example.MissingSharePickerLauncher'}, '1'),
        'two': ({'app_id': 'org.example.TestEditor'}, '2'),
        'three': ({'app_id': 'test-editor'}, '3'),
    }
    lines = [f'Window: Document (draft) ({handle})' for handle in tree]
    items = list(picker['sources'](lines, tree))
    assert [item.line for item in items] == lines
    assert items[0].icon and items[0].detail == 'Document (draft)'
    assert items[1].label == items[2].label == 'Test Editor'
    assert items[1].icon.equal(items[2].icon)
print('PASS: missing launcher, StartupWMClass and desktop ID')
