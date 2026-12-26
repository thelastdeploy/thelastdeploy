#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-oci-image-manifest"

student_exec --step-name "Traverse index.json and summarize OCI Image Manifest" \
  --cmd 'python3 - "$HOME/oci-labs/manifest/bundle" "$HOME/oci-labs/manifest/manifest-summary.txt" << "PY"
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
    f.write("mediaType=" + str(obj["mediaType"]) + "\n")
    f.write("config=" + str(obj["config"]["digest"]) + "\n")
    f.write("layers=" + str(len(obj["layers"])) + "\n")
PY
cat "$HOME/oci-labs/manifest/manifest-summary.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "mediaType="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI Image Manifest inspected and summarized."
