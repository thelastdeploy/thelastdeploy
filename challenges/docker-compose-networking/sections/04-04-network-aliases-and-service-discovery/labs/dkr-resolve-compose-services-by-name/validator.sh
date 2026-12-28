#!/bin/bash
# validator.sh — docker-compose-networking / 04-network-aliases-and-service-discovery / dkr-resolve-compose-services-by-name
set -euo pipefail

FILE="$HOME/cn-labs/resolve_check.txt"

if ! docker compose -p cn-resolve exec -T app nc -zv -w 2 cache 6379 >/dev/null 2>&1; then
  echo "FAIL: 'app' cannot reach 'cache:6379' in 'cn-resolve'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

SR=$(grep -E '^service_name_resolved=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PR=$(grep -E '^port_6379_reachable=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$SR" != "yes" ] || [ "$PR" != "yes" ]; then
  echo "FAIL: Expected service_name_resolved=yes and port_6379_reachable=yes in $FILE."
  exit 1
fi

echo "PASS: Compose service name resolution verified."
exit 0

