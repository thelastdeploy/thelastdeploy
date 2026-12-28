#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/proc-mon/top.txt"
if [ ! -f "$OUT" ] || ! grep -q "PID" "$OUT" || ! grep -q "sleep" "$OUT"; then
  echo "FAIL: $OUT must contain docker top output including PID header and sleep process."
  exit 1
fi

echo "PASS: Container processes monitored with docker top."

