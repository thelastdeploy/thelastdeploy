#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/sec-mnt/mount-review.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "ro=true" ]; then
  echo "FAIL: $OUT must contain 'ro=true'."
  exit 1
fi

echo "PASS: Read-only secret mount verified."

