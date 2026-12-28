#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 04-mount-selection-and-troubleshooting / dkr-resolve-bind-mount-permission-issues
set -euo pipefail

HOST_RES="$HOME/bm-labs/perm-host/result.txt"

if ! docker inspect bm-perm-app >/dev/null 2>&1 || [ "$(docker inspect bm-perm-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-perm-app' must exist and be running."
  exit 1
fi

if [ ! -f "$HOST_RES" ] || [ "$(tr -d '\r\n' < "$HOST_RES" | xargs)" != "bind-ok" ]; then
  echo "FAIL: Expected $HOST_RES to contain 'bind-ok'."
  exit 1
fi

echo "PASS: Bind mount permission issue resolved."
exit 0

