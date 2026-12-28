#!/bin/bash
# validator.sh — docker-compose-storage / 05-storage-options-and-permissions / dkr-configure-compose-volume-subpath
set -euo pipefail

CID=$(docker compose -p cs-subpath ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-subpath' is not running."
  exit 1
fi

VAL=$(docker compose -p cs-subpath exec -T app cat /app/data/hello.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "subpath-ok" ]; then
  echo "FAIL: Expected /app/data/hello.txt to contain 'subpath-ok', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Compose volume subpath mounted."
exit 0

