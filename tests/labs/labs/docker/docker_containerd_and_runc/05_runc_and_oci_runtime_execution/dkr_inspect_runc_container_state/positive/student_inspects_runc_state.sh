#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-runc-container-state"

student_exec --step-name "Create runc container, inspect state, and delete" \
  --cmd 'cd "$HOME/cr-labs/runc-state" && runc create cr-runc-state && runc state cr-runc-state > "$HOME/cr-labs/runc-state/state.json" && cat "$HOME/cr-labs/runc-state/state.json" && runc delete -f cr-runc-state' \
  --expect-exit-code 0 \
  --expect-stdout-contains '"status": "created"'

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: runc create, state, and delete lifecycle verified."
