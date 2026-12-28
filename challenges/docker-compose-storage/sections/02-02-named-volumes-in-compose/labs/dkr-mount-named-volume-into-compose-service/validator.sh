#!/bin/bash
# validator.sh — docker-compose-storage / 02-named-volumes-in-compose / dkr-mount-named-volume-into-compose-service
set -euo pipefail

FILE="$HOME/cs-labs/mount/compose.yaml"
if [ ! -f "$FILE" ] || ! grep -q 'type: volume' "$FILE"; then
  echo "FAIL: Expected long syntax 'type: volume' in $FILE."
  exit 1
fi

CID=$(docker compose -p cs-mount ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in 'cs-mount' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-mount_web-content" and .Destination=="/usr/share/nginx/html")' >/dev/null 2>&1; then
  echo "FAIL: 'cs-mount_web-content' is not mounted at '/usr/share/nginx/html'."
  exit 1
fi

echo "PASS: Named volume mounted with long syntax."
exit 0

