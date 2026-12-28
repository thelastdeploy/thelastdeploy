#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/mem-trend/samples.txt"
if [ ! -f "$OUT" ] || [ "$(wc -l < "$OUT")" -lt 2 ]; then
  echo "FAIL: $OUT must contain at least 2 memory samples."
  exit 1
fi

echo "PASS: Container memory trend sampled across allocation."

