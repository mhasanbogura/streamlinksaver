#!/usr/bin/env bash
# Release Stream Link Saver to GitHub with fixed asset name StreamLinkSaver.zip.
# Usage: ./release.sh v1.9.21
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="${GITHUB_REPO:-mhasanbogura/streamlinksaver}"
TAG="${1:-}"

if [[ -z "$TAG" ]]; then
  echo "Usage: $0 vX.Y.Z" >&2
  exit 1
fi

VERSION="${TAG#v}"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "ERROR: tag must look like vX.Y.Z (got: $TAG)" >&2
  exit 1
fi

if command -v python >/dev/null 2>&1; then
  PYTHON=python
elif command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
  PYTHON=python3
else
  echo "ERROR: Python 3 is required." >&2
  exit 1
fi

# Bump the Chrome manifest. build.sh copies the new version to Firefox and the
# popup reads its version label from the manifest at runtime.
"$PYTHON" - "$SCRIPT_DIR/Extension/Chrome/manifest.json" "$VERSION" <<'PY'
import json
import sys

manifest_path, version = sys.argv[1], sys.argv[2]

with open(manifest_path, encoding='utf-8') as file:
    manifest = json.load(file)
if manifest.get('version') != version:
    manifest['version'] = version
    print(f'Bumped manifest -> {version}')
else:
    print(f'Already {version}: manifest')
with open(manifest_path, 'w', encoding='utf-8', newline='\n') as file:
    json.dump(manifest, file, indent=2)
    file.write('\n')
PY

# Rebuild both browser builds and dist/StreamLinkSaver.zip.
"$SCRIPT_DIR/build.sh"

ZIP_PATH="$SCRIPT_DIR/dist/StreamLinkSaver.zip"
TITLE="Stream Link Saver $VERSION"
NOTES="Stream Link Saver $VERSION.
Chrome and Firefox builds included.
Built: $(date -u +%Y-%m-%dT%H:%M:%SZ)."

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  echo "Release $TAG exists - uploading/replacing $ZIP_PATH"
  gh release upload "$TAG" "$ZIP_PATH" --repo "$REPO" --clobber
else
  echo "Creating release $TAG on $REPO"
  gh release create "$TAG" "$ZIP_PATH" --repo "$REPO" --title "$TITLE" --notes "$NOTES"
fi

echo "Done: $REPO releases/tag/$TAG (asset: StreamLinkSaver.zip)"
