#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/monitor/stats-summary.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "res-mon-a" "$OUT" || ! grep -q "res-mon-b" "$OUT"; then
  echo "FAIL: $OUT must include stats for both res-mon-a and res-mon-b."
  exit 1
fi

echo "PASS: Multi-container resource usage monitored and recorded."

