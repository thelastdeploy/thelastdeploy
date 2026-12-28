#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 04-container-connectivity-testing / dkr-test-container-port-reachability
set -euo pipefail

FILE="$HOME/port-labs/tcp_check.txt"

if ! timeout 2 bash -c '</dev/tcp/127.0.0.1/9000' 2>/dev/null; then
  echo "FAIL: TCP port 9000 on 127.0.0.1 is not reachable."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

REACH=$(grep -E '^reachable=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PORT=$(grep -E '^port=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$REACH" != "yes" ] || [ "$PORT" != "9000" ]; then
  echo "FAIL: Expected reachable=yes and port=9000 in $FILE."
  exit 1
fi

echo "PASS: Container TCP port reachability verified."
exit 0

