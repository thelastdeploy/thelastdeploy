#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-running-tasks"

student_exec --step-name "List running containerd tasks in moby namespace" \
  --cmd 'ctr -n moby tasks ls > "$HOME/cr-labs/ctrd-tasks/tasks.txt" && cat "$HOME/cr-labs/ctrd-tasks/tasks.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RUNNING"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd running tasks inspected."

