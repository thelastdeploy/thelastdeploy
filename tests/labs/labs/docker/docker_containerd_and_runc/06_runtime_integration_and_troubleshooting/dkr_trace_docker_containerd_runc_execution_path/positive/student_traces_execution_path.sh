#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-trace-docker-containerd-runc-execution-path"

student_exec --step-name "Trace Docker ID, task PID, and shim PID" \
  --cmd 'CID=$(docker inspect --format "{{.Id}}" cr-trace-ctr) && PID=$(docker inspect --format "{{.State.Pid}}" cr-trace-ctr) && SPID=$(ps -o ppid= -p "$PID" | tr -d " ") && ctr -n moby tasks ls | grep -q "$CID" && printf "cid=%s\ntask_pid=%s\nshim_pid=%s\n" "$CID" "$PID" "$SPID" > "$HOME/cr-labs/trace-path/chain.txt" && cat "$HOME/cr-labs/trace-path/chain.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "cid="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Full Docker -> containerd -> shim execution chain traced."
