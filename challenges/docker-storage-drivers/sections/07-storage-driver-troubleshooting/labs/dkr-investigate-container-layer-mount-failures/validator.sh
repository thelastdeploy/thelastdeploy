#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/diag-mount/investigation.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

LIVE_DRV=$(docker info --format '{{.Driver}}')

grep -q "^FAILED_DRIVER=overlay2$" "$OUT" || { echo "FAIL: FAILED_DRIVER=overlay2 missing"; exit 1; }
grep -q "^ERROR_CODE=ENOENT$" "$OUT" || { echo "FAIL: ERROR_CODE=ENOENT missing"; exit 1; }
grep -q "^LIVE_DAEMON_DRIVER=$LIVE_DRV$" "$OUT" || { echo "FAIL: LIVE_DAEMON_DRIVER mismatch (expected $LIVE_DRV)"; exit 1; }
grep -q "^MANUAL_STORAGE_EDIT_SAFE=no$" "$OUT" || { echo "FAIL: MANUAL_STORAGE_EDIT_SAFE=no missing"; exit 1; }

echo "PASS: Container layer mount failure investigated."

