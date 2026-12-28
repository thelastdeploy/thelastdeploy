#!/bin/bash
# validator.sh — docker-engine-architecture / 02-docker-client-server-architecture / dkr-inspect-docker-engine-version
set -euo pipefail

VER_FILE="$HOME/docker-arch/server_version.txt"
API_FILE="$HOME/docker-arch/api_version.txt"

if [ ! -f "$VER_FILE" ] || [ ! -s "$VER_FILE" ]; then
  echo "FAIL: $VER_FILE not found or is empty."
  exit 1
fi

if [ ! -f "$API_FILE" ] || [ ! -s "$API_FILE" ]; then
  echo "FAIL: $API_FILE not found or is empty."
  exit 1
fi

EXPECTED_VER=$(docker version --format '{{.Server.Version}}')
EXPECTED_API=$(docker version --format '{{.Server.APIVersion}}')

ACTUAL_VER=$(tr -d '\r\n' < "$VER_FILE" | xargs)
ACTUAL_API=$(tr -d '\r\n' < "$API_FILE" | xargs)

if [ "$ACTUAL_VER" != "$EXPECTED_VER" ]; then
  echo "FAIL: Expected server version '$EXPECTED_VER', got '$ACTUAL_VER'."
  exit 1
fi

if [ "$ACTUAL_API" != "$EXPECTED_API" ]; then
  echo "FAIL: Expected API version '$EXPECTED_API', got '$ACTUAL_API'."
  exit 1
fi

echo "PASS: Docker Engine server and API versions verified."
exit 0

