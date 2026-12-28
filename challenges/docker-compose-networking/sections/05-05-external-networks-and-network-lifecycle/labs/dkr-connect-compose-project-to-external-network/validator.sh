#!/bin/bash
# validator.sh — docker-compose-networking / 05-external-networks-and-network-lifecycle / dkr-connect-compose-project-to-external-network
set -euo pipefail

CID=$(docker compose -p cn-ext ps -q worker 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'worker' in 'cn-ext' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("shared-backbone")' >/dev/null 2>&1; then
  echo "FAIL: 'worker' is not attached to external network 'shared-backbone'."
  exit 1
fi

echo "PASS: Compose project connected to external network 'shared-backbone'."
exit 0

