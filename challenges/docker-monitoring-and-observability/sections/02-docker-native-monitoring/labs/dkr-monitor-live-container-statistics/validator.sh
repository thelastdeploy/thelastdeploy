#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/stats/live-stats.txt"
if [ ! -f "$OUT" ] || ! grep -q "obs-stats-app" "$OUT"; then
  echo "FAIL: $OUT must contain docker stats output for obs-stats-app."
  exit 1
fi

echo "PASS: Live container statistics captured."

