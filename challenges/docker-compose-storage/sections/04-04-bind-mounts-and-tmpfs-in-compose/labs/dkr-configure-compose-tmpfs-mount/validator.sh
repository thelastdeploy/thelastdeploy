#!/bin/bash
# validator.sh — docker-compose-storage / 04-bind-mounts-and-tmpfs-in-compose / dkr-configure-compose-tmpfs-mount
set -euo pipefail

CID=$(docker compose -p cs-tmpfs ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-tmpfs' is not running."
  exit 1
fi

FS_LINE=$(docker compose -p cs-tmpfs exec -T app df -Pm /tmp/ram 2>/dev/null | tail -n1 || true)
FS_TYPE=$(echo "$FS_LINE" | awk '{print $1}')
SIZE_MB=$(echo "$FS_LINE" | awk '{print $2}')

if [ "$FS_TYPE" != "tmpfs" ] || [ "$SIZE_MB" != "32" ]; then
  echo "FAIL: Expected tmpfs mount of 32 MB at /tmp/ram, got fs='$FS_TYPE' size='${SIZE_MB:-<unknown>}' MB."
  exit 1
fi

echo "PASS: Compose tmpfs mount configured with 32 MiB size."
exit 0

