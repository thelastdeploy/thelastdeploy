#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/health-state/state.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "healthy" ]; then
  echo "FAIL: $OUT must contain 'healthy'."
  exit 1
fi

echo "PASS: Container health state inspected."

