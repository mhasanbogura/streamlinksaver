#!/usr/bin/env bash
# Build script for Stream Link Saver.
# Syncs Extension/Firefox from Extension/Chrome with a Firefox manifest,
# then creates dist/StreamLinkSaver.zip (fixed name, no version).
# Usage: ./build.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXT_DIR="$SCRIPT_DIR/Extension"
CHROME_DIR="$EXT_DIR/Chrome"
FIREFOX_DIR="$EXT_DIR/Firefox"
DIST_DIR="$SCRIPT_DIR/dist"
ZIP_NAME="StreamLinkSaver.zip"
ZIP_PATH="$DIST_DIR/$ZIP_NAME"
STAGE_DIR="$DIST_DIR/stage"

if command -v python >/dev/null 2>&1; then
  PYTHON=python
elif command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
  PYTHON=python3
else
  echo "ERROR: Python 3 is required." >&2
  exit 1
fi

if [[ ! -f "$CHROME_DIR/manifest.json" ]]; then
  echo "ERROR: missing $CHROME_DIR/manifest.json" >&2
  exit 1
fi

# --- Sync Firefox build from Chrome, keep the Firefox-only background file ---
FIREFOX_EXTRA="$FIREFOX_DIR/firefox-background.js"
if [[ ! -f "$FIREFOX_EXTRA" ]]; then
  echo "ERROR: missing $FIREFOX_EXTRA" >&2
  exit 1
fi

STAGE_FIREFOX="$(mktemp -d)"
trap 'rm -rf "$STAGE_FIREFOX"' EXIT
cp "$FIREFOX_EXTRA" "$STAGE_FIREFOX/firefox-background.js"
cp -a "$CHROME_DIR/." "$STAGE_FIREFOX/"

rm -rf "$FIREFOX_DIR"
mkdir -p "$FIREFOX_DIR"
cp -a "$STAGE_FIREFOX/." "$FIREFOX_DIR/"

"$PYTHON" - "$CHROME_DIR/manifest.json" "$FIREFOX_DIR/manifest.json" <<'PY'
import json
import sys

chrome_path, firefox_path = sys.argv[1], sys.argv[2]
with open(chrome_path, encoding='utf-8') as file:
    manifest = json.load(file)

manifest['background'] = {
    'scripts': ['config.js', 'firefox-background.js'],
}
manifest['browser_specific_settings'] = {
    'gecko': {
        'id': 'streamlinksaver@mhasanbogura.github.io',
        'strict_min_version': '109.0',
    }
}

with open(firefox_path, 'w', encoding='utf-8', newline='\n') as file:
    json.dump(manifest, file, indent=2)
    file.write('\n')

print(f"Firefox manifest: {manifest['name']} {manifest['version']} ({manifest['browser_specific_settings']['gecko']['id']})")
PY

for manifest in "$CHROME_DIR/manifest.json" "$FIREFOX_DIR/manifest.json"; do
  "$PYTHON" - "$manifest" <<'PY'
import json
import sys
with open(sys.argv[1], encoding='utf-8') as file:
    json.load(file)
print('Manifest OK:', sys.argv[1])
PY
done

# --- Package with top-level Stream Link Saver/Chrome and Stream Link Saver/Firefox ---
mkdir -p "$DIST_DIR"
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/Stream Link Saver"
cp -a "$CHROME_DIR" "$STAGE_DIR/Stream Link Saver/Chrome"
cp -a "$FIREFOX_DIR" "$STAGE_DIR/Stream Link Saver/Firefox"
rm -f "$ZIP_PATH"

"$PYTHON" - "$STAGE_DIR" "$ZIP_PATH" <<'PY'
import os
import sys
import zipfile

stage, zip_path = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(zip_path, 'w', zipfile.ZIP_DEFLATED) as archive:
    for root, dirs, files in os.walk(stage):
        dirs.sort()
        files.sort()
        rel_root = os.path.relpath(root, stage)
        if rel_root != '.':
            arc_dir = rel_root.replace(os.sep, '/') + '/'
            info = zipfile.ZipInfo(arc_dir)
            info.external_attr = (0o40755 << 16) | 0x10
            archive.writestr(info, b'')
        for name in files:
            full = os.path.join(root, name)
            arc = os.path.relpath(full, stage).replace(os.sep, '/')
            archive.write(full, arc)
PY

rm -rf "$STAGE_DIR"

VERSION="$("$PYTHON" - "$CHROME_DIR/manifest.json" <<'PY'
import json
import sys
with open(sys.argv[1], encoding='utf-8') as file:
    print(json.load(file)['version'])
PY
)"

echo "Built: $ZIP_PATH (version $VERSION)"
echo "Chrome build:  $CHROME_DIR"
echo "Firefox build: $FIREFOX_DIR"
unzip -l "$ZIP_PATH" | sed -n '1,12p' || true
