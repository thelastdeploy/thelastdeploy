#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/compat/eval.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker info --format '{{.Driver}}')
if docker info 2>/dev/null | grep -qi "io.containerd.snapshotter"; then
  SNAP="yes"
else
  SNAP="no"
fi
if docker info --format '{{.SecurityOptions}}' | grep -qi "rootless"; then
  ROOTLESS="yes"
else
  ROOTLESS="no"
fi

grep -q "^DRIVER=$DRV$" "$OUT" || { echo "FAIL: DRIVER mismatch (expected $DRV)"; exit 1; }
grep -q "^SNAPSHOTTER_ENABLED=$SNAP$" "$OUT" || { echo "FAIL: SNAPSHOTTER_ENABLED mismatch (expected $SNAP)"; exit 1; }
grep -q "^ROOTLESS=$ROOTLESS$" "$OUT" || { echo "FAIL: ROOTLESS mismatch (expected $ROOTLESS)"; exit 1; }

echo "PASS: Storage driver compatibility evaluated."

