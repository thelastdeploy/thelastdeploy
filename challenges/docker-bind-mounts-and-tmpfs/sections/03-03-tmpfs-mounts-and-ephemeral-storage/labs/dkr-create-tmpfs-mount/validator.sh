#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 03-tmpfs-mounts-and-ephemeral-storage / dkr-create-tmpfs-mount
set -euo pipefail

if ! docker inspect bm-tmpfs-app >/dev/null 2>&1 || [ "$(docker inspect bm-tmpfs-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-tmpfs-app' must exist and be running."
  exit 1
fi

HAS_TMPFS_FLAG=$(docker inspect bm-tmpfs-app --format '{{json .HostConfig.Tmpfs}}' | jq -e 'has("/tmp/cache")' >/dev/null 2>&1 && echo yes || echo no)
HAS_MOUNT_FLAG=$(docker inspect bm-tmpfs-app --format '{{json .HostConfig.Mounts}}' | jq -e '.[] | select(.Type=="tmpfs" and .Target=="/tmp/cache")' >/dev/null 2>&1 && echo yes || echo no)

if [ "$HAS_TMPFS_FLAG" != "yes" ] && [ "$HAS_MOUNT_FLAG" != "yes" ]; then
  echo "FAIL: Expected a tmpfs mount at '/tmp/cache' on 'bm-tmpfs-app'."
  exit 1
fi

echo "PASS: tmpfs mount created at /tmp/cache."
exit 0

