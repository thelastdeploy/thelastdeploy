#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/corr-shim/correlation.txt"
TPID=$(docker inspect --format '{{.State.Pid}}' cr-corr-ctr)
SPID=$(ps -o ppid= -p "$TPID" | tr -d ' ')

if [ ! -f "$OUT" ] || ! grep -qx "task_pid=$TPID" "$OUT" || ! grep -qx "shim_pid=$SPID" "$OUT"; then
  echo "FAIL: $OUT must contain 'task_pid=$TPID' and 'shim_pid=$SPID'."
  exit 1
fi

echo "PASS: containerd task PID $TPID correlated with shim PID $SPID."

