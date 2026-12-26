#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-overlayfs-and-containerd-snapshots"

student_exec --step-name "Compare container driver, image RootFS type, and mode" \
  --cmd 'C_DRV=$(docker inspect -f "{{.GraphDriver.Name}}" sd-snap-ctr)
ROOTFS=$(docker image inspect -f "{{.RootFS.Type}}" alpine:3.19)
MODE="graphdriver"; docker info 2>/dev/null | grep -qi "io.containerd.snapshotter" && MODE="snapshotter"
cat << EOF > "$HOME/sd-labs/snap-compare/compare.txt"
CONTAINER_DRIVER=$C_DRV
IMAGE_ROOTFS_TYPE=$ROOTFS
MODE=$MODE
EOF
cat "$HOME/sd-labs/snap-compare/compare.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONTAINER_DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OverlayFS and containerd snapshotter comparison verified."

