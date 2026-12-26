#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-trace-oci-image-layer-descriptors"

student_exec --step-name "Extract layer digests and sizes from Image Manifest" \
  --cmd 'python3 - "$HOME/oci-labs/layers/bundle" "$HOME/oci-labs/layers/layers.txt" << "PY"
import json, os, sys
root, out = sys.argv[1], sys.argv[2]
def read_blob(dig):
    with open(os.path.join(root, "blobs/sha256", dig.split(":")[1])) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
while "manifests" in obj:
    obj = read_blob(obj["manifests"][0]["digest"])
with open(out, "w") as f:
    for l in obj["layers"]:
        f.write(str(l["digest"]) + " " + str(l["size"]) + "\n")
PY
cat "$HOME/oci-labs/layers/layers.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI layer descriptors traced and verified."
