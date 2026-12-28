#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 03-container-names-and-network-aliases / dkr-investigate-alias-resolution-across-networks
set -euo pipefail

FILE="$HOME/dns-labs/alias_scope.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

PUB=$(grep -E '^front_resolves_public=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
INT=$(grep -E '^front_resolves_internal=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$PUB" != "yes" ] || [ "$INT" != "no" ]; then
  echo "FAIL: Expected front_resolves_public=yes and front_resolves_internal=no in $FILE."
  exit 1
fi

echo "PASS: Network-scoped alias isolation verified."
exit 0

