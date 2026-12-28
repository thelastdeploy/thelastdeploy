#!/bin/bash
# validator.sh — docker-compose-storage / 03-volume-naming-and-lifecycle / dkr-use-external-compose-volume
set -euo pipefail

FILE="$HOME/cs-labs/ext/compose.yaml"
if [ ! -f "$FILE" ] || ! grep -q 'external: true' "$FILE"; then
  echo "FAIL: Expected 'external: true' in $FILE."
  exit 1
fi

CID=$(docker compose -p cs-ext ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-ext' is not running."
  exit 1
fi

VAL=$(docker compose -p cs-ext exec -T app cat /data/seed.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "external-seed" ]; then
  echo "FAIL: Expected /data/seed.txt to contain 'external-seed', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: External Compose volume attached and data verified."
exit 0

