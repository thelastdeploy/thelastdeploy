#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-process-namespace-membership"

student_exec --step-name "Read container pid and net namespace symlinks" \
  --cmd 'PID=$(docker inspect --format "{{.State.Pid}}" nc-ns-ctr) && readlink "/proc/$PID/ns/pid" "/proc/$PID/ns/net" > "$HOME/nc-labs/ns-member/proc-ns.txt" && cat "$HOME/nc-labs/ns-member/proc-ns.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid:["

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container process namespace membership inspected."

