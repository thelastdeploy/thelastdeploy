#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/cpu-stats/cpu-usage.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "res-cpu-watch" "$OUT" || ! grep -q "%" "$OUT"; then
  echo "FAIL: $OUT does not contain docker stats output for 'res-cpu-watch'."
  exit 1
fi

echo "PASS: Container CPU consumption snapshot captured."

