#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/danger-id/findings.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "sec-chk-2" "$OUT" || ! grep -qx "sec-chk-3" "$OUT" || grep -q "sec-chk-1" "$OUT"; then
  echo "FAIL: $OUT must list 'sec-chk-2' and 'sec-chk-3' only."
  exit 1
fi

echo "PASS: Dangerous container configurations identified."

