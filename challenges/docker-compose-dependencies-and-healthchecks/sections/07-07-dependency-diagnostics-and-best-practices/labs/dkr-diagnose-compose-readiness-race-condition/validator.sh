#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 07-dependency-diagnostics-and-best-practices / dkr-diagnose-compose-readiness-race-condition
set -euo pipefail

FILE="$HOME/cdh-labs/race/compose.yaml"
COND=$(docker compose -f "$FILE" config --format json | jq -r '.services.web.depends_on.db.condition // empty')
if [ "$COND" != "service_healthy" ]; then
  echo "FAIL: Expected web.depends_on.db.condition='service_healthy' in $FILE."
  exit 1
fi

WEB_ID=$(docker compose -p cdh-race ps -q web 2>/dev/null || true)
if [ -z "$WEB_ID" ] || [ "$(docker inspect "$WEB_ID" --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Service 'web' in 'cdh-race' must be running."
  exit 1
fi

echo "PASS: Readiness race condition resolved with healthcheck + service_healthy."
exit 0

