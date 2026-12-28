#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/runc-fail/fixed.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "runc-fixed-ok" ]; then
  echo "FAIL: $OUT must contain 'runc-fixed-ok' from runc run cr-runc-fixed."
  exit 1
fi

echo "PASS: runc bundle root.path failure diagnosed and fixed."

