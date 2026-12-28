#!/bin/bash
# validator.sh — docker-compose-storage / 06-stateful-service-storage-workflows / dkr-migrate-data-between-compose-volumes
set -euo pipefail

if ! docker volume inspect cs-mig-new >/dev/null 2>&1; then
  echo "FAIL: Volume 'cs-mig-new' does not exist."
  exit 1
fi

CID=$(docker compose -p cs-mig ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-mig' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-mig-new" and .Destination=="/data")' >/dev/null 2>&1; then
  echo "FAIL: 'app' must mount 'cs-mig-new' at '/data'."
  exit 1
fi

VAL=$(docker compose -p cs-mig exec -T app cat /data/ledger.dat 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "tx-100" ]; then
  echo "FAIL: Expected /data/ledger.dat to contain 'tx-100', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Data migrated from cs-mig-old to cs-mig-new."
exit 0

