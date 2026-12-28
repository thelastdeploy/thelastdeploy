#!/bin/bash
# validator.sh — docker-bridge-networking / 04-bridge-network-addressing-and-troubleshooting / dkr-diagnose-bridge-network-connectivity
set -euo pipefail

if ! docker inspect br-web --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("br-diag-net")' >/dev/null 2>&1; then
  echo "FAIL: 'br-web' is not connected to 'br-diag-net'."
  exit 1
fi

if ! docker exec br-web nc -zv -w 2 br-db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'br-web' cannot reach 'br-db:5432'."
  exit 1
fi

echo "PASS: Bridge network connectivity diagnosed and restored."
exit 0

