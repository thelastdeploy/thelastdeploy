#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/driver-compare/comparison.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker info --format '{{.Driver}}')
if grep -q overlay /proc/filesystems; then
  HAS_OFS="yes"
else
  HAS_OFS="no"
fi

grep -q "^ACTIVE_DRIVER=$DRV$" "$OUT" || { echo "FAIL: ACTIVE_DRIVER mismatch (expected $DRV)"; exit 1; }
grep -q "^OVERLAY_IN_PROC_FILESYSTEMS=$HAS_OFS$" "$OUT" || { echo "FAIL: OVERLAY_IN_PROC_FILESYSTEMS mismatch (expected $HAS_OFS)"; exit 1; }
grep -q "^VFS_USES_COW=no$" "$OUT" || { echo "FAIL: VFS_USES_COW=no missing"; exit 1; }
grep -q "^OVERLAY_USES_COW=yes$" "$OUT" || { echo "FAIL: OVERLAY_USES_COW=yes missing"; exit 1; }

echo "PASS: Storage driver comparison verified."

