#!/bin/bash
# validator.sh — docker-compose-networking / 02-default-compose-network / dkr-test-service-communication-in-compose
set -euo pipefail

FILE="$HOME/cn-labs/comm_check.txt"

if ! docker compose -p cn-comm exec -T client wget -qO- http://web >/dev/null 2>&1; then
  echo "FAIL: Service 'client' cannot reach 'http://web' in 'cn-comm'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ST=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$ST" != "reachable" ]; then
  echo "FAIL: Expected status=reachable in $FILE, got '${ST:-<missing>}'."
  exit 1
fi

echo "PASS: Compose service-to-service communication verified."
exit 0

