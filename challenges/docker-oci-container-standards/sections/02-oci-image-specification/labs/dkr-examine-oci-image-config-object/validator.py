#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/config-obj/config-summary.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(python3 - "$HOME/oci-labs/config-obj/bundle" <<'PY'
import json, os, sys
root = sys.argv[1]
def read_blob(dig):
    with open(os.path.join(root, "blobs/sha256", dig.split(":")[1])) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
while "manifests" in obj:
    obj = read_blob(obj["manifests"][0]["digest"])
cfg = read_blob(obj["config"]["digest"])
print(f"os={cfg['os']}")
print(f"arch={cfg['architecture']}")
print(f"diff_ids={len(cfg['rootfs']['diff_ids'])}")
PY
)

for line in $EXPECTED; do
  if ! grep -qx "$line" "$OUT"; then
    echo "FAIL: Missing '$line' in $OUT."
    exit 1
  fi
done

echo "PASS: OCI Image Config object examined."

