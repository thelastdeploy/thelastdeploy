#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-oci-mount-definitions"

student_exec --step-name "Extract mount definitions from config.json" \
  --cmd 'jq -r ".mounts[] | \"\(.destination):\(.type)\"" "$HOME/oci-labs/mounts/config.json" > "$HOME/oci-labs/mounts/mounts.txt" && cat "$HOME/oci-labs/mounts/mounts.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "/proc:proc"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI mount definitions extracted."

