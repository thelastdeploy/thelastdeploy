#!/bin/bash
# validator.sh — docker-engine-architecture / 03-docker-daemon-and-engine / dkr-check-docker-engine-status
set -euo pipefail

FILE="$HOME/docker-arch/engine_status.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_STATE=$(systemctl is-active docker)
EXPECTED_VERSION=$(docker info --format '{{.ServerVersion}}')

ACTUAL_STATE=$(grep -E '^state=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_VERSION=$(grep -E '^version=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_STATE" != "$EXPECTED_STATE" ]; then
  echo "FAIL: Expected state='$EXPECTED_STATE', got '${ACTUAL_STATE:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_VERSION" != "$EXPECTED_VERSION" ]; then
  echo "FAIL: Expected version='$EXPECTED_VERSION', got '${ACTUAL_VERSION:-<missing>}'."
  exit 1
fi

echo "PASS: Docker Engine status and server version verified."
exit 0

