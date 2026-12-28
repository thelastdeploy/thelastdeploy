#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 04-health-conditioned-dependencies / dkr-configure-service-started-condition
set -euo pipefail

FILE="$HOME/cdh-labs/cond-started/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

COND=$(docker compose -f "$FILE" config --format json | jq -r '.services.worker.depends_on.broker.condition // empty')
if [ "$COND" != "service_started" ]; then
  echo "FAIL: Expected worker.depends_on.broker.condition='service_started', got '${COND:-<missing>}'."
  exit 1
fi

RUNNING=$(docker compose -p cdh-started ps --services --filter status=running)
for svc in broker worker; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running in 'cdh-started'."
    exit 1
  fi
done

echo "PASS: service_started dependency condition configured."
exit 0

