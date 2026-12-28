#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 06-one-shot-and-initialization-services / dkr-configure-compose-migration-service
set -euo pipefail

FILE="$HOME/cdh-labs/migrate/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

CFG=$(docker compose -f "$FILE" config --format json)
C1=$(echo "$CFG" | jq -r '.services.migrator.depends_on.db.condition // empty')
C2=$(echo "$CFG" | jq -r '.services.app.depends_on.migrator.condition // empty')

if [ "$C1" != "service_healthy" ] || [ "$C2" != "service_completed_successfully" ]; then
  echo "FAIL: Expected migrator->db (service_healthy) and app->migrator (service_completed_successfully)."
  exit 1
fi

APP_ID=$(docker compose -p cdh-migrate ps -q app 2>/dev/null || true)
if [ -z "$APP_ID" ]; then
  echo "FAIL: Service 'app' in 'cdh-migrate' is not running."
  exit 1
fi

VAL=$(docker compose -p cdh-migrate exec -T app cat /data/schema.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "v2" ]; then
  echo "FAIL: Expected /data/schema.txt to contain 'v2', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Migration chain db -> migrator -> app verified."
exit 0

