#!/bin/bash
# validator.sh — docker-installation-and-configuration / 02-installing-docker-engine / dkr-verify-docker-installation
set -euo pipefail

FILE="$HOME/docker-install/verify.txt"

if ! docker info >/dev/null 2>&1; then
  echo "FAIL: Docker daemon is not responding to 'docker info'."
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "FAIL: 'docker compose version' failed."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACTUAL=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACTUAL" != "docker-ok" ]; then
  echo "FAIL: Expected 'docker-ok' in $FILE, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Docker Engine installation verified end-to-end."
exit 0

