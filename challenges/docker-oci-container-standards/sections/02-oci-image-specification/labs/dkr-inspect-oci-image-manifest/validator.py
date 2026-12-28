#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/manifest/manifest-summary.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(python3 - "$HOME/oci-labs/manifest/bundle" <<'PY'
import json, os, sys
root = sys.argv[1]
def read_blob(dig):
    h = dig.split(":")[1]
    with open(os.path.join(root, "blobs/sha256", h)) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
while "manifests" in obj:
    obj = read_blob(obj["manifests"][0]["digest"])
print(f"mediaType={obj['mediaType']}")
print(f"config={obj['config']['digest']}")
print(f"layers={len(obj['layers'])}")
PY
)

for line in $EXPECTED; do
  if ! grep -qx "$line" "$OUT"; then
    echo "FAIL: Missing '$line' in $OUT."
    exit 1
  fi
done

echo "PASS: OCI Image Manifest inspected and summarized."

