#!/bin/bash
# validator.sh — docker-compose-storage / 06-stateful-service-storage-workflows / dkr-configure-compose-database-persistence
set -euo pipefail

CID=$(docker compose -p cs-db ps -q db 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'db' in 'cs-db' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-db_pg-data" and .Destination=="/var/lib/postgresql/data")' >/dev/null 2>&1; then
  echo "FAIL: Volume 'cs-db_pg-data' is not mounted at '/var/lib/postgresql/data'."
  exit 1
fi

VER=$(docker compose -p cs-db exec -T db cat /var/lib/postgresql/data/version.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VER" != "schema_v1" ]; then
  echo "FAIL: Expected version.txt='schema_v1', got '${VER:-<missing>}'."
  exit 1
fi

echo "PASS: Compose database persistence verified."
exit 0

