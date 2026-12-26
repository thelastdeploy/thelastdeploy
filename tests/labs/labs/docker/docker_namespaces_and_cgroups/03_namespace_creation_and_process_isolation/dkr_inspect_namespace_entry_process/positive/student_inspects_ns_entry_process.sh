#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-namespace-entry-process"

student_exec --step-name "Extract NSpid mapping from /proc/<pid>/status" \
  --cmd 'PID=$(docker inspect --format "{{.State.Pid}}" nc-entry-ctr) && grep "^NSpid:" "/proc/$PID/status" > "$HOME/nc-labs/nspid/nspid.txt" && cat "$HOME/nc-labs/nspid/nspid.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "NSpid:"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: NSpid mapping inspected for container entry process."

