#!/usr/bin/env bash
set -euo pipefail

TAR="$HOME/bx-labs/amd64-arm64/out.tar"
if [ ! -f "$TAR" ]; then
  echo "FAIL: $TAR not found."
  exit 1
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
tar -xf "$TAR" -C "$TMP_DIR" index.json blobs >/dev/null 2>&1 || true

if ! python3 - "$TMP_DIR" <<'PY'
import glob, json, os, sys
root = sys.argv[1]
archs = set()
for p in glob.glob(os.path.join(root, "blobs/sha256/*")):
    try:
        with open(p) as f:
            d = json.load(f)
    except Exception:
        continue
    for m in d.get("manifests", []):
        plat = m.get("platform", {})
        if plat.get("architecture"):
            archs.add(f"{plat.get('os')}/{plat.get('architecture')}")
assert "linux/amd64" in archs and "linux/arm64" in archs, f"Missing platforms, found {archs}"
PY
then
  echo "FAIL: $TAR does not contain both linux/amd64 and linux/arm64 platform manifests."
  exit 1
fi

echo "PASS: Multi-platform OCI archive built for linux/amd64 and linux/arm64."

