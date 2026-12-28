#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/pid1/host-pid.txt"
EXPECTED=$(docker inspect --format '{{.State.Pid}}' rti-pid1)

if [ ! -f "$OUT" ] || [ "$(tr -d ' \r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected host PID '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Container PID 1 correlated with host PID $EXPECTED."

