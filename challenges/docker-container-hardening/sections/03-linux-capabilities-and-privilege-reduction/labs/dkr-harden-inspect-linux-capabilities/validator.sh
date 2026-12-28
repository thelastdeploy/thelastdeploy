#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/caps/cap-status.txt"
if [ ! -f "$OUT" ] || ! grep -q "CapEff:" "$OUT" || ! grep -q "CapBnd:" "$OUT"; then
  echo "FAIL: $OUT must contain CapEff: and CapBnd: lines."
  exit 1
fi

echo "PASS: Container capability bitmasks inspected."

