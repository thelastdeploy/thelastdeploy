#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 01-bind-mount-fundamentals / dkr-observe-bind-mount-file-synchronization
set -euo pipefail

HOST_F="$HOME/bm-labs/sync/from_container.txt"
CONT_F=$(docker exec bm-sync-app cat /workspace/from_host.txt 2>/dev/null | tr -d '\r\n' | xargs || true)

if [ "$CONT_F" != "host-sync" ]; then
  echo "FAIL: Expected /workspace/from_host.txt inside container to contain 'host-sync', got '${CONT_F:-<missing>}'."
  exit 1
fi

if [ ! -f "$HOST_F" ] || [ "$(tr -d '\r\n' < "$HOST_F" | xargs)" != "container-sync" ]; then
  echo "FAIL: Expected $HOST_F on host to contain 'container-sync'."
  exit 1
fi

echo "PASS: Two-way bind mount synchronization verified."
exit 0

