#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/cpu-diag/hot-container.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "obs-cpu-busy" ]; then
  echo "FAIL: $OUT must contain 'obs-cpu-busy'."
  exit 1
fi

echo "PASS: CPU bottleneck container identified."

