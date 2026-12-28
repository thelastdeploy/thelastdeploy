#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 03-mounting-volumes-into-containers / dkr-persist-container-data-with-volumes
set -euo pipefail

if ! docker inspect vol-persist-reader >/dev/null 2>&1; then
  echo "FAIL: Container 'vol-persist-reader' does not exist."
  exit 1
fi

if [ "$(docker inspect vol-persist-reader --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'vol-persist-reader' is not running."
  exit 1
fi

MOUNTS=$(docker inspect vol-persist-reader --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Name=="vol-persist-db" and .Destination=="/data")' >/dev/null 2>&1; then
  echo "FAIL: Volume 'vol-persist-db' is not mounted at '/data' in 'vol-persist-reader'."
  exit 1
fi

CONTENT=$(docker exec vol-persist-reader cat /data/db.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$CONTENT" != "record=101" ]; then
  echo "FAIL: Expected /data/db.txt to contain 'record=101', got '${CONTENT:-<missing>}'."
  exit 1
fi

echo "PASS: Container data persisted across container replacement."
exit 0

