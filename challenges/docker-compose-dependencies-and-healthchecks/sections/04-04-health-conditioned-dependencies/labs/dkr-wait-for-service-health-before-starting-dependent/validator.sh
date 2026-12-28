#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 04-health-conditioned-dependencies / dkr-wait-for-service-health-before-starting-dependent
set -euo pipefail

FILE="$HOME/cdh-labs/cond-healthy/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

COND=$(docker compose -f "$FILE" config --format json | jq -r '.services.api.depends_on.db.condition // empty')
if [ "$COND" != "service_healthy" ]; then
  echo "FAIL: Expected api.depends_on.db.condition='service_healthy', got '${COND:-<missing>}'."
  exit 1
fi

DB_ID=$(docker compose -p cdh-healthy ps -q db 2>/dev/null || true)
API_ID=$(docker compose -p cdh-healthy ps -q api 2>/dev/null || true)
if [ -z "$DB_ID" ] || [ -z "$API_ID" ]; then
  echo "FAIL: Both 'db' and 'api' must be running in 'cdh-healthy'."
  exit 1
fi

if [ "$(docker inspect "$DB_ID" --format '{{.State.Health.Status}}' 2>/dev/null || true)" != "healthy" ]; then
  echo "FAIL: Service 'db' is not healthy."
  exit 1
fi

echo "PASS: Dependent service waited for service_healthy."
exit 0

