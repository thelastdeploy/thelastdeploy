#!/bin/bash
# validator.sh — docker-compose-storage / 02-named-volumes-in-compose / dkr-declare-compose-named-volume
set -euo pipefail

if ! docker volume inspect cs-declare_app-data >/dev/null 2>&1; then
  echo "FAIL: Volume 'cs-declare_app-data' does not exist."
  exit 1
fi

CID=$(docker compose -p cs-declare ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-declare' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-declare_app-data" and .Destination=="/var/lib/app")' >/dev/null 2>&1; then
  echo "FAIL: 'cs-declare_app-data' is not mounted at '/var/lib/app' in 'app'."
  exit 1
fi

echo "PASS: Named volume declared and mounted in Compose."
exit 0

