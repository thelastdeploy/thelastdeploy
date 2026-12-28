#!/bin/bash
# validator.sh — docker-compose-networking / 02-default-compose-network / dkr-investigate-compose-service-network-membership
set -euo pipefail

FILE="$HOME/cn-labs/membership.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

SN=$(grep -E '^shared_network=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
BA=$(grep -E '^both_attached=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$SN" != "cn-member_default" ] || [ "$BA" != "yes" ]; then
  echo "FAIL: Expected shared_network=cn-member_default and both_attached=yes in $FILE."
  exit 1
fi

echo "PASS: Service network membership verified."
exit 0

