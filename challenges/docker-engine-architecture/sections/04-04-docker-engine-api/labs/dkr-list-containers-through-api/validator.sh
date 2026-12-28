#!/bin/bash
# validator.sh — docker-engine-architecture / 04-docker-engine-api / dkr-list-containers-through-api
set -euo pipefail

FILE="$HOME/docker-arch/api_container_id.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_ID=$(docker inspect api-inspect-target --format '{{.Id}}')
ACTUAL_ID=$(tr -d '\r\n' < "$FILE" | xargs)

if [ "$ACTUAL_ID" != "$EXPECTED_ID" ]; then
  echo "FAIL: Expected container ID '$EXPECTED_ID', got '$ACTUAL_ID'."
  exit 1
fi

echo "PASS: Container ID retrieved from Docker Engine API."
exit 0

