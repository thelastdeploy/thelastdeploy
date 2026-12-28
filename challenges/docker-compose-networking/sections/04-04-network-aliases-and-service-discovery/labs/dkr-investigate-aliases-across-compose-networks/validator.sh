#!/bin/bash
# validator.sh — docker-compose-networking / 04-network-aliases-and-service-discovery / dkr-investigate-aliases-across-compose-networks
set -euo pipefail

FILE="$HOME/cn-labs/alias_scope.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

PUB=$(grep -E '^edge_resolves_public_gw=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
INT=$(grep -E '^edge_resolves_internal_gw=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$PUB" != "yes" ] || [ "$INT" != "no" ]; then
  echo "FAIL: Expected edge_resolves_public_gw=yes and edge_resolves_internal_gw=no in $FILE."
  exit 1
fi

echo "PASS: Network-scoped Compose aliases verified."
exit 0

