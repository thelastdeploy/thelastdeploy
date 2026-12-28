#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/perf-write/results.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

L_BYTES=$(docker exec sd-perf-ctr stat -c %s /tmp/layer.bin 2>/dev/null || echo 0)
V_BYTES=$(docker exec sd-perf-ctr stat -c %s /vol/vol.bin 2>/dev/null || echo 0)
if [[ "$L_BYTES" -ne 4194304 || "$V_BYTES" -ne 4194304 ]]; then
  echo "FAIL: Expected 4194304 bytes in both /tmp/layer.bin and /vol/vol.bin."
  exit 1
fi

grep -q "^LAYER_FILE_BYTES=4194304$" "$OUT" || { echo "FAIL: LAYER_FILE_BYTES=4194304 missing"; exit 1; }
grep -q "^VOL_FILE_BYTES=4194304$" "$OUT" || { echo "FAIL: VOL_FILE_BYTES=4194304 missing"; exit 1; }

echo "PASS: Container layer vs volume write verified."

