#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/caps-inspect/cap-compare.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

COUNT=$(grep -c "CapEff:" "$OUT" || true)
if [ "$COUNT" -lt 2 ] || ! grep -q "0000000000000000" "$OUT"; then
  echo "FAIL: $OUT must contain both default CapEff and dropped CapEff (0000000000000000)."
  exit 1
fi

echo "PASS: Container Linux capability masks inspected and compared."

