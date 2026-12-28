#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/correlate/correlation.txt"
if [ ! -f "$OUT" ] || ! grep -q "healthy" "$OUT" || ! grep -q "obs-corr-app" "$OUT"; then
  echo "FAIL: $OUT must include both 'healthy' status and obs-corr-app stats."
  exit 1
fi

echo "PASS: Container health status and resource metrics correlated."

