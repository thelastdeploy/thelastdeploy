#!/bin/bash
# validator.sh — docker-compose-networking / 05-external-networks-and-network-lifecycle / dkr-configure-compose-network-names-and-lifecycle
set -euo pipefail

if ! docker network inspect custom-company-bus >/dev/null 2>&1; then
  echo "FAIL: Network 'custom-company-bus' does not exist."
  exit 1
fi

CID=$(docker compose -p cn-named ps -q node 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'node' in 'cn-named' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("custom-company-bus")' >/dev/null 2>&1; then
  echo "FAIL: 'node' is not attached to 'custom-company-bus'."
  exit 1
fi

echo "PASS: Explicit Compose network name 'custom-company-bus' configured."
exit 0

