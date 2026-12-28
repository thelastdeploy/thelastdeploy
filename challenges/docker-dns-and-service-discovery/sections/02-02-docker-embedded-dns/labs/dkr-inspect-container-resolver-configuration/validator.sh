#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 02-docker-embedded-dns / dkr-inspect-container-resolver-configuration
set -euo pipefail

FILE="$HOME/dns-labs/resolver_compare.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

DEF=$(grep -E '^default_uses_embedded=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
USR=$(grep -E '^user_uses_embedded=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$DEF" != "no" ] || [ "$USR" != "yes" ]; then
  echo "FAIL: Expected default_uses_embedded=no and user_uses_embedded=yes in $FILE."
  exit 1
fi

echo "PASS: Container resolver configurations compared."
exit 0

