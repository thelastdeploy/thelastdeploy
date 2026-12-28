#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 02-docker-embedded-dns / dkr-test-container-name-resolution
set -euo pipefail

FILE="$HOME/dns-labs/resolved_ip.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker inspect dns-target --format '{{json .NetworkSettings.Networks}}' | jq -r '.["dns-test-net"].IPAddress')
ACT=$(tr -d '\r\n' < "$FILE" | xargs)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: Expected IP '$EXP', got '$ACT'."
  exit 1
fi

echo "PASS: Container name resolution verified."
exit 0

