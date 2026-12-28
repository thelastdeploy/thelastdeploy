#!/bin/bash
# validator.sh — docker-bridge-networking / 02-default-and-user-defined-bridges / dkr-compare-default-and-user-defined-bridges
set -euo pipefail

FILE="$HOME/br-labs/bridge_compare.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

DEF=$(grep -E '^default_dns=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
USR=$(grep -E '^user_defined_dns=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$DEF" != "no" ] || [ "$USR" != "yes" ]; then
  echo "FAIL: Expected default_dns=no and user_defined_dns=yes in $FILE."
  exit 1
fi

echo "PASS: Default vs user-defined bridge DNS behavior verified."
exit 0

