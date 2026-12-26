#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-execute-container-through-runc"

student_exec --step-name "Execute OCI bundle directly with runc run" \
  --cmd 'cd "$HOME/cr-labs/runc-exec" && runc run cr-runc-demo > "$HOME/cr-labs/runc-exec/output.txt" && cat "$HOME/cr-labs/runc-exec/output.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "runc-exec-ok"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Disposable bundle executed directly through runc."
