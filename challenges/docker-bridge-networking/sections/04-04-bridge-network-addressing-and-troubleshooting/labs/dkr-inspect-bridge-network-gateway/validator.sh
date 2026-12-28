#!/bin/bash
# validator.sh — docker-bridge-networking / 04-bridge-network-addressing-and-troubleshooting / dkr-inspect-bridge-network-gateway
set -euo pipefail

FILE="$HOME/br-labs/gateway.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

GW=$(grep -E '^gateway=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$GW" != "172.30.0.1" ]; then
  echo "FAIL: Expected gateway=172.30.0.1 in $FILE, got '${GW:-<missing>}'."
  exit 1
fi

echo "PASS: Bridge network gateway verified."
exit 0

