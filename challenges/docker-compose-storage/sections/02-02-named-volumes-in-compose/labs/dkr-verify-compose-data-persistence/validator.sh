#!/bin/bash
# validator.sh — docker-compose-storage / 02-named-volumes-in-compose / dkr-verify-compose-data-persistence
set -euo pipefail

DB_ID=$(docker compose -p cs-persist ps -q db 2>/dev/null || true)
if [ -z "$DB_ID" ]; then
  echo "FAIL: Service 'db' in 'cs-persist' is not running."
  exit 1
fi

ROW=$(docker compose -p cs-persist exec -T db cat /data/rows.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$ROW" != "persisted-row-1" ]; then
  echo "FAIL: Expected /data/rows.txt to contain 'persisted-row-1', got '${ROW:-<missing>}'."
  exit 1
fi

echo "PASS: Compose volume data persisted across down/up."
exit 0

