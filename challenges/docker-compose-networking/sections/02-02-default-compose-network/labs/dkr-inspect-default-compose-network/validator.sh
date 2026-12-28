#!/bin/bash
# validator.sh — docker-compose-networking / 02-default-compose-network / dkr-inspect-default-compose-network
set -euo pipefail

FILE="$HOME/cn-labs/default_net.txt"

if ! docker network inspect cn-def-app_default >/dev/null 2>&1; then
  echo "FAIL: Network 'cn-def-app_default' does not exist (did you run 'docker compose up -d'?)."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

NN=$(grep -E '^network_name=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
DR=$(grep -E '^driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$NN" != "cn-def-app_default" ] || [ "$DR" != "bridge" ]; then
  echo "FAIL: Expected network_name=cn-def-app_default and driver=bridge in $FILE."
  exit 1
fi

echo "PASS: Default Compose network inspected."
exit 0

