#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/layers/layers.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(python3 - "$HOME/oci-labs/layers/bundle" <<'PY'
import json, os, sys
root = sys.argv[1]
def read_blob(dig):
    with open(os.path.join(root, "blobs/sha256", dig.split(":")[1])) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
while "manifests" in obj:
    obj = read_blob(obj["manifests"][0]["digest"])
for l in obj["layers"]:
    print(f"{l['digest']} {l['size']}")
PY
)

while IFS= read -r line; do
  if ! grep -qx "$line" "$OUT"; then
    echo "FAIL: Missing layer descriptor '$line' in $OUT."
    exit 1
  fi
done <<< "$EXPECTED"

echo "PASS: OCI layer descriptors traced and verified."

