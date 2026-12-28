#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/snap-compare/compare.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

C_DRV=$(docker inspect -f '{{.GraphDriver.Name}}' sd-snap-ctr 2>/dev/null || true)
ROOTFS=$(docker image inspect -f '{{.RootFS.Type}}' alpine:3.19)
if docker info 2>/dev/null | grep -qi "io.containerd.snapshotter"; then
  MODE="snapshotter"
else
  MODE="graphdriver"
fi

grep -q "^CONTAINER_DRIVER=$C_DRV$" "$OUT" || { echo "FAIL: CONTAINER_DRIVER mismatch (expected $C_DRV)"; exit 1; }
grep -q "^IMAGE_ROOTFS_TYPE=$ROOTFS$" "$OUT" || { echo "FAIL: IMAGE_ROOTFS_TYPE mismatch (expected $ROOTFS)"; exit 1; }
grep -q "^MODE=$MODE$" "$OUT" || { echo "FAIL: MODE mismatch (expected $MODE)"; exit 1; }

echo "PASS: OverlayFS and containerd snapshotter comparison verified."

