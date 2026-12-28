#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 03-tmpfs-mounts-and-ephemeral-storage / dkr-configure-tmpfs-mount-options
set -euo pipefail

if ! docker inspect bm-tmpfs-opts >/dev/null 2>&1 || [ "$(docker inspect bm-tmpfs-opts --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-tmpfs-opts' must exist and be running."
  exit 1
fi

FS_LINE=$(docker exec bm-tmpfs-opts df -Pm /mnt/ram 2>/dev/null | tail -n1 || true)
FS_TYPE=$(echo "$FS_LINE" | awk '{print $1}')
SIZE_MB=$(echo "$FS_LINE" | awk '{print $2}')

if [ "$FS_TYPE" != "tmpfs" ]; then
  echo "FAIL: Expected /mnt/ram to be tmpfs, got '$FS_TYPE'."
  exit 1
fi

if [ "$SIZE_MB" != "64" ]; then
  echo "FAIL: Expected /mnt/ram size to be 64 MB, got '${SIZE_MB:-<unknown>}' MB."
  exit 1
fi

echo "PASS: tmpfs mount configured with 64m size limit."
exit 0

