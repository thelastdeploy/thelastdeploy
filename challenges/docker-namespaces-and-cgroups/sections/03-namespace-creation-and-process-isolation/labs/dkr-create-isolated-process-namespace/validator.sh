#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/unshare-pid/pid.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "pid=1" ]; then
  echo "FAIL: $OUT must contain 'pid=1'."
  exit 1
fi

echo "PASS: Isolated PID namespace created with entry process PID 1."

