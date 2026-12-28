#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/nspid/nspid.txt"
PID=$(docker inspect --format '{{.State.Pid}}' nc-entry-ctr)
EXPECTED=$(grep '^NSpid:' "/proc/$PID/status" | tr -d '\r\n')

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: NSpid mapping inspected for container entry process."

