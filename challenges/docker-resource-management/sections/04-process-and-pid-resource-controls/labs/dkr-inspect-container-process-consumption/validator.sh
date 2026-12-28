#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/pid-watch/pids.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VAL=$(tr -d ' \r\n' < "$OUT")
if ! [[ "$VAL" =~ ^[0-9]+$ ]] || [ "$VAL" -lt 2 ]; then
  echo "FAIL: Expected a numeric PID count >= 2 in $OUT, got '$VAL'."
  exit 1
fi

echo "PASS: Container PID consumption inspected ($VAL active PIDs)."

