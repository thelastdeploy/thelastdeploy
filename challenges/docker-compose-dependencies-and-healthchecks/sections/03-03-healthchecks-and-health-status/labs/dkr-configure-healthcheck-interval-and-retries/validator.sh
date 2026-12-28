#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 03-healthchecks-and-health-status / dkr-configure-healthcheck-interval-and-retries
set -euo pipefail

FILE="$HOME/cdh-labs/hc-tune/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

CFG=$(docker compose -f "$FILE" config --format json)
INT=$(echo "$CFG" | jq -r '.services.svc.healthcheck.interval // empty')
RET=$(echo "$CFG" | jq -r '.services.svc.healthcheck.retries // empty')

if [ "$INT" != "3s" ] || [ "$RET" != "4" ]; then
  echo "FAIL: Expected interval=3s and retries=4, got interval='$INT' retries='$RET'."
  exit 1
fi

CID=$(docker compose -p cdh-hc-tune ps -q svc 2>/dev/null || true)
if [ -z "$CID" ] || [ "$(docker inspect "$CID" --format '{{.State.Health.Status}}' 2>/dev/null || true)" != "healthy" ]; then
  echo "FAIL: Service 'svc' must be running and healthy."
  exit 1
fi

echo "PASS: Healthcheck interval and retries configured."
exit 0

