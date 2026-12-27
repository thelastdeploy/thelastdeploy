#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-experiment-with-unshare-command"

student_exec --step-name "Run isolated UTS namespace with unshare" \
  --cmd 'unshare --uts sh -c "hostname ns-test-host && hostname" > "$HOME/nc-labs/unshare-uts/uts.txt" && cat "$HOME/nc-labs/unshare-uts/uts.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ns-test-host"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Isolated UTS namespace tested without altering host hostname."

