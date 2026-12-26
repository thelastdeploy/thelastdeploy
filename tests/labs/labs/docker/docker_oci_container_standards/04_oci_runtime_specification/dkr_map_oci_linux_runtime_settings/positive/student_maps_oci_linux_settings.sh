#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-map-oci-linux-runtime-settings"

student_exec --step-name "Extract Linux namespace types from config.json" \
  --cmd 'jq -r ".linux.namespaces[].type" "$HOME/oci-labs/linux-rt/config.json" > "$HOME/oci-labs/linux-rt/namespaces.txt" && cat "$HOME/oci-labs/linux-rt/namespaces.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI Linux namespaces mapped."

