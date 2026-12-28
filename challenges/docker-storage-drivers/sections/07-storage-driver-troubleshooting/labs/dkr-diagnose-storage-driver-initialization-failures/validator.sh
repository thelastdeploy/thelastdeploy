#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/diag-init/diagnosis.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^CONFIGURED_DRIVER=overlay2$" "$OUT" || { echo "FAIL: CONFIGURED_DRIVER=overlay2 missing"; exit 1; }
grep -q "^DATA_ROOT=/mnt/xfs-data/docker$" "$OUT" || { echo "FAIL: DATA_ROOT=/mnt/xfs-data/docker missing"; exit 1; }
grep -q "^ROOT_CAUSE=missing_d_type$" "$OUT" || { echo "FAIL: ROOT_CAUSE=missing_d_type missing"; exit 1; }
grep -q "^REMEDIATION=reformat_xfs_with_ftype_1$" "$OUT" || { echo "FAIL: REMEDIATION=reformat_xfs_with_ftype_1 missing"; exit 1; }

echo "PASS: Storage driver initialization failure diagnosed."

