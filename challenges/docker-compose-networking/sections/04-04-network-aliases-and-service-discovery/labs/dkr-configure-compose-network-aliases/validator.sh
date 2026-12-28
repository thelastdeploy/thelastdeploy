#!/bin/bash
# validator.sh — docker-compose-networking / 04-network-aliases-and-service-discovery / dkr-configure-compose-network-aliases
set -euo pipefail

BACK_ID=$(docker compose -p cn-aliases ps -q backend 2>/dev/null || true)
CALL_ID=$(docker compose -p cn-aliases ps -q caller 2>/dev/null || true)

if [ -z "$BACK_ID" ] || [ -z "$CALL_ID" ]; then
  echo "FAIL: Both 'backend' and 'caller' must be running in 'cn-aliases'."
  exit 1
fi

ALIASES=$(docker inspect "$BACK_ID" --format '{{json .NetworkSettings.Networks}}' | jq -r '.["cn-aliases_service-net"].Aliases // [] | join(",")')
if [[ "$ALIASES" != *"payments-api"* ]]; then
  echo "FAIL: Expected alias 'payments-api' on 'service-net' for 'backend'."
  exit 1
fi

if ! docker compose -p cn-aliases exec -T caller wget -qO- http://payments-api >/dev/null 2>&1; then
  echo "FAIL: 'caller' cannot reach 'http://payments-api'."
  exit 1
fi

echo "PASS: Compose network alias 'payments-api' configured and reachable."
exit 0

