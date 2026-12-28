#!/bin/bash
# validator.sh — docker-engine-architecture / 04-docker-engine-api / dkr-query-docker-engine-api
set -euo pipefail

FILE="$HOME/docker-arch/api_ping.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACTUAL=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACTUAL" != "OK" ]; then
  echo "FAIL: Expected 'OK' from /_ping endpoint, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Docker Engine API /_ping response verified."
exit 0

