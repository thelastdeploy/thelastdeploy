#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 04-mount-selection-and-troubleshooting / dkr-compare-volume-bind-and-tmpfs-mounts
set -euo pipefail

if ! docker inspect bm-multi-mount >/dev/null 2>&1 || [ "$(docker inspect bm-multi-mount --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-multi-mount' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect bm-multi-mount --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="volume" and .Name=="bm-named-vol" and .Destination=="/var/lib/data")' >/dev/null 2>&1; then
  echo "FAIL: Expected volume 'bm-named-vol' at '/var/lib/data'."
  exit 1
fi

if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="bind" and .Destination=="/etc/cfg" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: Expected read-only bind mount at '/etc/cfg'."
  exit 1
fi

HAS_TMPFS_FLAG=$(docker inspect bm-multi-mount --format '{{json .HostConfig.Tmpfs}}' | jq -e 'has("/tmp/scratch")' >/dev/null 2>&1 && echo yes || echo no)
HAS_MOUNT_FLAG=$(docker inspect bm-multi-mount --format '{{json .HostConfig.Mounts}}' | jq -e '.[] | select(.Type=="tmpfs" and .Target=="/tmp/scratch")' >/dev/null 2>&1 && echo yes || echo no)

if [ "$HAS_TMPFS_FLAG" != "yes" ] && [ "$HAS_MOUNT_FLAG" != "yes" ]; then
  echo "FAIL: Expected tmpfs mount at '/tmp/scratch'."
  exit 1
fi

echo "PASS: Volume, read-only bind mount, and tmpfs mount combined on one container."
exit 0

