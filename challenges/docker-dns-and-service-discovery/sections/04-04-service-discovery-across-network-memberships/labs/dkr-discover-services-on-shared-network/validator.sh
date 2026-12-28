#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 04-service-discovery-across-network-memberships / dkr-discover-services-on-shared-network
set -euo pipefail

if ! docker inspect dns-cache >/dev/null 2>&1 || [ "$(docker inspect dns-cache --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-cache' must exist and be running."
  exit 1
fi

ALIASES=$(docker inspect dns-cache --format '{{json .NetworkSettings.Networks}}' | jq -r '.["dns-shared-net"].Aliases // [] | join(",")')
if [[ "$ALIASES" != *"cache"* ]]; then
  echo "FAIL: Expected alias 'cache' on 'dns-shared-net' for 'dns-cache'."
  exit 1
fi

if ! docker exec dns-app nc -zv -w 2 dns-db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'dns-app' cannot reach 'dns-db:5432'."
  exit 1
fi

if ! docker exec dns-app nc -zv -w 2 cache 11211 >/dev/null 2>&1; then
  echo "FAIL: 'dns-app' cannot reach 'cache:11211'."
  exit 1
fi

echo "PASS: Services discovered on shared network."
exit 0

