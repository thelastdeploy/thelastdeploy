#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/trace-path/chain.txt"
CID=$(docker inspect --format '{{.Id}}' cr-trace-ctr)
PID=$(docker inspect --format '{{.State.Pid}}' cr-trace-ctr)
SPID=$(ps -o ppid= -p "$PID" | tr -d ' ')

if [ ! -f "$OUT" ] || ! grep -qx "cid=$CID" "$OUT" || ! grep -qx "task_pid=$PID" "$OUT" || ! grep -qx "shim_pid=$SPID" "$OUT"; then
  echo "FAIL: $OUT does not match cid=$CID, task_pid=$PID, shim_pid=$SPID."
  exit 1
fi

echo "PASS: Full Docker -> containerd -> shim execution chain traced."

