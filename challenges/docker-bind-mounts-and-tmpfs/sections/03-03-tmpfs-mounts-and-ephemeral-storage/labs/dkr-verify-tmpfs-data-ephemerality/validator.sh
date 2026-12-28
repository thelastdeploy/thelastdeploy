#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 03-tmpfs-mounts-and-ephemeral-storage / dkr-verify-tmpfs-data-ephemerality
set -euo pipefail

FILE="$HOME/bm-labs/tmpfs_ephem.txt"

if ! docker inspect bm-tmpfs-ephem >/dev/null 2>&1 || [ "$(docker inspect bm-tmpfs-ephem --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-tmpfs-ephem' must exist and be running."
  exit 1
fi

if docker exec bm-tmpfs-ephem test -e /run/secrets/token.txt; then
  echo "FAIL: /run/secrets/token.txt still exists (did you restart bm-tmpfs-ephem?)."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VAL=$(grep -E '^persisted_after_restart=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$VAL" != "no" ]; then
  echo "FAIL: Expected persisted_after_restart=no in $FILE, got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: tmpfs ephemerality across container restart verified."
exit 0

