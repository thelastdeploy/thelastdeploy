#!/bin/bash
# validator.sh — docker-engine-architecture / 02-docker-client-server-architecture / dkr-identify-docker-client-and-server
set -euo pipefail

FILE="$HOME/docker-arch/client_server.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_CLIENT=$(command -v docker)
ACTUAL_CLIENT=$(grep -E '^client=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_SOCKET=$(grep -E '^socket=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ -z "$ACTUAL_CLIENT" ] || [ "$ACTUAL_CLIENT" != "$EXPECTED_CLIENT" ]; then
  echo "FAIL: Expected 'client=$EXPECTED_CLIENT', got '${ACTUAL_CLIENT:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_SOCKET" != "/var/run/docker.sock" ] && [ "$ACTUAL_SOCKET" != "/run/docker.sock" ]; then
  echo "FAIL: Expected 'socket=/var/run/docker.sock', got '${ACTUAL_SOCKET:-<missing>}'."
  exit 1
fi

if [ ! -S "$ACTUAL_SOCKET" ]; then
  echo "FAIL: Socket '$ACTUAL_SOCKET' does not exist or is not a Unix socket."
  exit 1
fi

echo "PASS: Docker client binary and daemon socket identified."
exit 0

