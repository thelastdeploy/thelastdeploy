#!/bin/bash
# validator.sh — docker-bridge-networking / 03-container-communication-on-bridge-networks / dkr-investigate-bridge-container-isolation
set -euo pipefail

FILE="$HOME/br-labs/isolation.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VAL=$(grep -E '^cross_bridge_reachable=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$VAL" != "no" ]; then
  echo "FAIL: Expected cross_bridge_reachable=no in $FILE, got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Cross-bridge isolation verified."
exit 0

