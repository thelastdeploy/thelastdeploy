#!/bin/bash
# validator.sh — docker-compose-networking / 03-custom-networks-and-service-segmentation / dkr-define-custom-compose-network
set -euo pipefail

if ! docker network inspect cn-custom_app-net >/dev/null 2>&1; then
  echo "FAIL: Network 'cn-custom_app-net' does not exist."
  exit 1
fi

CID=$(docker compose -p cn-custom ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in 'cn-custom' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("cn-custom_app-net")' >/dev/null 2>&1; then
  echo "FAIL: Service 'web' is not attached to 'cn-custom_app-net'."
  exit 1
fi

echo "PASS: Custom Compose network defined and attached."
exit 0

