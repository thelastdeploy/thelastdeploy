#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/img-audit/user-audit.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "sec-root-img=" "$OUT" || ! grep -qx "sec-nonroot-img=10001:10001" "$OUT"; then
  echo "FAIL: $OUT must contain 'sec-root-img=' and 'sec-nonroot-img=10001:10001'."
  exit 1
fi

echo "PASS: Image User metadata inspected and recorded."

