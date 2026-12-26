#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-isolated-process-namespace"

student_exec --step-name "Create isolated PID namespace with unshare" \
  --cmd 'unshare --pid --fork sh -c "echo pid=\$\$" > "$HOME/nc-labs/unshare-pid/pid.txt" && cat "$HOME/nc-labs/unshare-pid/pid.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid=1"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Isolated PID namespace created with entry process PID 1."

