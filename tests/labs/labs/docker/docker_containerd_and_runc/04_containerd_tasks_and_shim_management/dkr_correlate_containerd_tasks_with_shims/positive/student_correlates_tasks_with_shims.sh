#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-correlate-containerd-tasks-with-shims"

student_exec --step-name "Correlate task PID with parent containerd-shim PID" \
  --cmd 'TPID=$(docker inspect --format "{{.State.Pid}}" cr-corr-ctr) && SPID=$(ps -o ppid= -p "$TPID" | tr -d " ") && printf "task_pid=%s\nshim_pid=%s\n" "$TPID" "$SPID" > "$HOME/cr-labs/corr-shim/correlation.txt" && cat "$HOME/cr-labs/corr-shim/correlation.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "task_pid="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd task PID"

