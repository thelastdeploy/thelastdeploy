#!/bin/bash
set -euo pipefail

SIZE_FILE="$HOME/sd-labs/rw-growth/size.txt"
if [[ ! -f "$SIZE_FILE" ]]; then
  echo "FAIL: $SIZE_FILE does not exist."
  exit 1
fi

FILE_BYTES=$(docker exec sd-rw-ctr stat -c %s /tmp/payload.bin 2>/dev/null || echo 0)
if [[ "$FILE_BYTES" -lt 5242880 ]]; then
  echo "FAIL: /tmp/payload.bin in sd-rw-ctr is missing or smaller than 5 MiB."
  exit 1
fi

grep -qiE "(MB|MiB|virtual)" "$SIZE_FILE" || { echo "FAIL: $SIZE_FILE does not contain docker ps -s size output."; exit 1; }

echo "PASS: Container writable layer growth measured."

