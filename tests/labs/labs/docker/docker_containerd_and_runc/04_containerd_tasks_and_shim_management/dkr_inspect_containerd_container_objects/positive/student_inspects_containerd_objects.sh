#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-container-objects"

student_exec --step-name "Inspect containerd container object JSON" \
  --cmd 'CID=$(docker inspect --format "{{.Id}}" cr-obj-ctr) && ctr -n moby containers info "$CID" > "$HOME/cr-labs/ctrd-obj/container-info.json" && jq "{ID, Runtime}" "$HOME/cr-labs/ctrd-obj/container-info.json"' \
  --expect-exit-code 0 \
  --expect-stdout-contains '"ID":'

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd container object metadata inspected."

