#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-oci-image-config-object"

student_exec --step-name "Extract Image Config os, arch, and diff_ids count" \
  --cmd 'python3 - "$HOME/oci-labs/config-obj/bundle" "$HOME/oci-labs/config-obj/config-summary.txt" << "PY"
import json, os, sys
root, out = sys.argv[1], sys.argv[2]
def read_blob(dig):
    with open(os.path.join(root, "blobs/sha256", dig.split(":")[1])) as f:
        return json.load(f)
idx = json.load(open(os.path.join(root, "index.json")))
obj = read_blob(idx["manifests"][0]["digest"])
while "manifests" in obj:
    obj = read_blob(obj["manifests"][0]["digest"])
cfg = read_blob(obj["config"]["digest"])
with open(out, "w") as f:
    f.write("os=" + str(cfg["os"]) + "\n")
    f.write("arch=" + str(cfg["architecture"]) + "\n")
    f.write("diff_ids=" + str(len(cfg["rootfs"]["diff_ids"])) + "\n")
PY
cat "$HOME/oci-labs/config-obj/config-summary.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "os="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI Image Config object examined."
