#!/bin/bash
# validator.sh — docker-compose-storage / 03-volume-naming-and-lifecycle / dkr-configure-explicit-compose-volume-name
set -euo pipefail

if ! docker volume inspect custom-app-storage >/dev/null 2>&1; then
  echo "FAIL: Volume 'custom-app-storage' does not exist."
  exit 1
fi

CID=$(docker compose -p cs-explicit ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-explicit' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="custom-app-storage" and .Destination=="/data")' >/dev/null 2>&1; then
  echo "FAIL: 'custom-app-storage' is not mounted at '/data' in 'app'."
  exit 1
fi

echo "PASS: Explicit Compose volume name configured."
exit 0

