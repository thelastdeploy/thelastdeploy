#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/blkio-stats/io-stats.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "res-io-watch" "$OUT" || ! grep -q "/" "$OUT"; then
  echo "FAIL: $OUT must contain BlockIO stats (e.g., 'res-io-watch ... / ...')."
  exit 1
fi

echo "PASS: Container BlockIO statistics inspected and recorded."

