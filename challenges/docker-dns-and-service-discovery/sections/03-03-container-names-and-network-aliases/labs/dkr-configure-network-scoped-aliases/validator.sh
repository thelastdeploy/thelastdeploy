#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 03-container-names-and-network-aliases / dkr-configure-network-scoped-aliases
set -euo pipefail

if ! docker inspect dns-backend-1 >/dev/null 2>&1 || [ "$(docker inspect dns-backend-1 --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-backend-1' must exist and be running."
  exit 1
fi

ALIASES=$(docker inspect dns-backend-1 --format '{{json .NetworkSettings.Networks}}' | jq -r '.["dns-alias-net"].Aliases // [] | join(",")')
if [[ "$ALIASES" != *"api-service"* ]]; then
  echo "FAIL: Expected alias 'api-service' on 'dns-alias-net' for 'dns-backend-1', got '$ALIASES'."
  exit 1
fi

if ! docker exec dns-caller wget -qO- http://api-service >/dev/null 2>&1; then
  echo "FAIL: 'dns-caller' cannot reach 'http://api-service'."
  exit 1
fi

echo "PASS: Network-scoped alias 'api-service' configured and reachable."
exit 0

