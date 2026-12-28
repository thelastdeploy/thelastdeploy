#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 06-dns-and-service-discovery-troubleshooting / dkr-investigate-dns-failures-between-containers
set -euo pipefail

ALIASES=$(docker inspect dns-auth-svc --format '{{json .NetworkSettings.Networks}}' | jq -r '.["dns-mismatch-net"].Aliases // [] | join(",")')
if [[ "$ALIASES" != *"auth-service"* ]]; then
  echo "FAIL: Expected alias 'auth-service' on 'dns-mismatch-net' for 'dns-auth-svc'."
  exit 1
fi

if ! docker exec dns-api-caller wget -qO- http://auth-service >/dev/null 2>&1; then
  echo "FAIL: 'dns-api-caller' cannot reach 'http://auth-service'."
  exit 1
fi

echo "PASS: Alias mismatch fixed and service reachable."
exit 0

