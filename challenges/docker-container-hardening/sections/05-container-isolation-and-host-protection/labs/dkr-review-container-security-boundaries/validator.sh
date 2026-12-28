#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/boundaries/violation.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "hrd-bnd-b" ]; then
  echo "FAIL: $OUT must contain 'hrd-bnd-b'."
  exit 1
fi

echo "PASS: Host isolation boundary violation identified."

