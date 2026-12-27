#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-oci-image-index"

student_exec --step-name "Extract multi-platform entries from OCI Image Index" \
  --cmd 'python3 - "$HOME/oci-labs/index/bundle" "$HOME/oci-labs/index/platforms.txt" << "PY"
import json, os, sys
root, out = sys.argv[1], sys.argv[2]
def read_blob(dig):
    with open(os.path.join(root, "blobs/sha256", dig.split(":")[1])) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
with open(out, "w") as f:
    for m in obj.get("manifests", []):
        p = m.get("platform", {})
        if p.get("os") and p.get("architecture"):
            f.write(p["os"] + "/" + p["architecture"] + "\n")
PY
cat "$HOME/oci-labs/index/platforms.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/amd64"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-platform OCI Image Index inspected."
