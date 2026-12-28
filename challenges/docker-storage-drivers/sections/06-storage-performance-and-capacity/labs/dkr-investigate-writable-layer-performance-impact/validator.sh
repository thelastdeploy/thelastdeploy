#!/bin/bash
set -euo pipefail

AFTER="$HOME/sd-labs/rw-impact/after-size.txt"
RES="$HOME/sd-labs/rw-impact/result.txt"
if [[ ! -f "$AFTER" || ! -f "$RES" ]]; then
  echo "FAIL: Missing $AFTER or $RES."
  exit 1
fi

SIZE_BYTES=$(docker exec sd-impact-ctr stat -c %s /opt/bigfile.dat 2>/dev/null || echo 0)
if [[ "$SIZE_BYTES" -le 4194304 ]]; then
  echo "FAIL: /opt/bigfile.dat in sd-impact-ctr was not appended to."
  exit 1
fi

grep -qiE "(MB|MiB|virtual)" "$AFTER" || { echo "FAIL: $AFTER missing docker ps -s output."; exit 1; }
grep -q "^COPY_UP_AMPLIFICATION=true$" "$RES" || { echo "FAIL: COPY_UP_AMPLIFICATION=true missing."; exit 1; }

echo "PASS: Copy-up write amplification verified."

