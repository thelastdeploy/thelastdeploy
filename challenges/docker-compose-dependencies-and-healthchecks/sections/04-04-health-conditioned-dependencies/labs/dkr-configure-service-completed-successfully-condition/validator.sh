#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 04-health-conditioned-dependencies / dkr-configure-service-completed-successfully-condition
set -euo pipefail

FILE="$HOME/cdh-labs/cond-done/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

COND=$(docker compose -f "$FILE" config --format json | jq -r '.services.app.depends_on.init.condition // empty')
if [ "$COND" != "service_completed_successfully" ]; then
  echo "FAIL: Expected app.depends_on.init.condition='service_completed_successfully', got '${COND:-<missing>}'."
  exit 1
fi

APP_ID=$(docker compose -p cdh-done ps -q app 2>/dev/null || true)
if [ -z "$APP_ID" ]; then
  echo "FAIL: Service 'app' in 'cdh-done' is not running."
  exit 1
fi

VAL=$(docker compose -p cdh-done exec -T app cat /shared/init.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "done" ]; then
  echo "FAIL: Expected /shared/init.txt to contain 'done', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: service_completed_successfully dependency condition verified."
exit 0

