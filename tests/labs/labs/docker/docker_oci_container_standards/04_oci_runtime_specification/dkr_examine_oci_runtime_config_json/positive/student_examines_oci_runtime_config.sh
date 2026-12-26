#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-oci-runtime-config-json"

student_exec --step-name "Generate OCI runtime config.json and summarize" \
  --cmd 'cd "$HOME/oci-labs/rt-spec" && runc spec && VER=$(jq -r .ociVersion config.json) && RPATH=$(jq -r .root.path config.json) && printf "ociVersion=%s\nrootPath=%s\n" "$VER" "$RPATH" > spec-summary.txt && cat spec-summary.txt' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ociVersion="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime config.json generated and inspected."

