#!/bin/bash
set -euo pipefail

DF_FILE="$HOME/sd-labs/capacity/system-df.txt"
SIZE_FILE="$HOME/sd-labs/capacity/container-size.txt"
if [[ ! -f "$DF_FILE" || ! -f "$SIZE_FILE" ]]; then
  echo "FAIL: Missing $DF_FILE or $SIZE_FILE."
  exit 1
fi

grep -q "Images" "$DF_FILE" || { echo "FAIL: $DF_FILE missing Images row."; exit 1; }
grep -q "Containers" "$DF_FILE" || { echo "FAIL: $DF_FILE missing Containers row."; exit 1; }
grep -qiE "(MB|MiB|virtual)" "$SIZE_FILE" || { echo "FAIL: $SIZE_FILE missing container size output."; exit 1; }

echo "PASS: Container storage consumption analyzed."

