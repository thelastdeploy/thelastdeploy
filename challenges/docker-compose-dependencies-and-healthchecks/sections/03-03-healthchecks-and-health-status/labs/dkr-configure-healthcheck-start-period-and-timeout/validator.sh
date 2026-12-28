#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 03-healthchecks-and-health-status / dkr-configure-healthcheck-start-period-and-timeout
set -euo pipefail

FILE="$HOME/cdh-labs/hc-start/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

CFG=$(docker compose -f "$FILE" config --format json)
SP=$(echo "$CFG" | jq -r '.services["slow-svc"].healthcheck.start_period // empty')
TO=$(echo "$CFG" | jq -r '.services["slow-svc"].healthcheck.timeout // empty')

if [ "$SP" != "5s" ] || [ "$TO" != "2s" ]; then
  echo "FAIL: Expected start_period=5s and timeout=2s, got start_period='$SP' timeout='$TO'."
  exit 1
fi

CID=$(docker compose -p cdh-hc-start ps -q slow-svc 2>/dev/null || true)
if [ -z "$CID" ] || [ "$(docker inspect "$CID" --format '{{.State.Health.Status}}' 2>/dev/null || true)" != "healthy" ]; then
  echo "FAIL: Service 'slow-svc' must be running and healthy."
  exit 1
fi

echo "PASS: Healthcheck start_period and timeout configured."
exit 0

