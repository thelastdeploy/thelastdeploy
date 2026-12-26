#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-linux-namespace-types"

student_exec --step-name "List Linux namespace symlinks under /proc/self/ns" \
  --cmd 'ls -1 /proc/self/ns/ > "$HOME/nc-labs/ns-types/ns-list.txt" && cat "$HOME/nc-labs/ns-types/ns-list.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Linux namespace types inspected."

