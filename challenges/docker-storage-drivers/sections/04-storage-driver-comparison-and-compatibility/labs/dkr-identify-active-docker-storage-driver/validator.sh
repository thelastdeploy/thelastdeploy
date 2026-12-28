#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/active-driver/info.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker info --format '{{.Driver}}')
KERN=$(uname -r)

grep -q "^DRIVER=$DRV$" "$OUT" || { echo "FAIL: DRIVER mismatch (expected $DRV)"; exit 1; }
grep -q "^KERNEL=$KERN$" "$OUT" || { echo "FAIL: KERNEL mismatch (expected $KERN)"; exit 1; }

echo "PASS: Active storage driver identified."

