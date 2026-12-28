#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 06-one-shot-and-initialization-services / dkr-run-initialization-before-application-startup
set -euo pipefail

FILE="$HOME/cdh-labs/init-run/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

COND=$(docker compose -f "$FILE" config --format json | jq -r '.services.server.depends_on["seed-config"].condition // empty')
if [ "$COND" != "service_completed_successfully" ]; then
  echo "FAIL: Expected server->seed-config (service_completed_successfully), got '${COND:-<missing>}'."
  exit 1
fi

SRV_ID=$(docker compose -p cdh-init-run ps -q server 2>/dev/null || true)
if [ -z "$SRV_ID" ]; then
  echo "FAIL: Service 'server' in 'cdh-init-run' is not running."
  exit 1
fi

VAL=$(docker compose -p cdh-init-run exec -T server cat /cfg/app.conf 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "config=loaded" ]; then
  echo "FAIL: Expected /cfg/app.conf to contain 'config=loaded', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: One-shot initialization ran before application startup."
exit 0

