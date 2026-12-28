#!/bin/bash
# validator.sh — docker-compose-networking / 03-custom-networks-and-service-segmentation / dkr-verify-compose-network-isolation
set -euo pipefail

FILE="$HOME/cn-labs/isolation_check.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VAL=$(grep -E '^web_reaches_vault=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$VAL" != "no" ]; then
  echo "FAIL: Expected web_reaches_vault=no in $FILE, got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Compose network isolation verified."
exit 0

