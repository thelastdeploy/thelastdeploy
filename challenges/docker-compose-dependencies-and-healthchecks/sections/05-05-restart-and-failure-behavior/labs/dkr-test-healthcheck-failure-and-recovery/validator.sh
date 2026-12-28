#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 05-restart-and-failure-behavior / dkr-test-healthcheck-failure-and-recovery
set -euo pipefail

FILE="$HOME/cdh-labs/hc_recovery.txt"

SVC_ID=$(docker compose -p cdh-hc-rec ps -q svc 2>/dev/null || true)
if [ -z "$SVC_ID" ] || [ "$(docker inspect "$SVC_ID" --format '{{.State.Health.Status}}' 2>/dev/null || true)" != "healthy" ]; then
  echo "FAIL: Service 'svc' in 'cdh-hc-rec' is not healthy."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

RS=$(grep -E '^recovered_status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$RS" != "healthy" ]; then
  echo "FAIL: Expected recovered_status=healthy in $FILE, got '${RS:-<missing>}'."
  exit 1
fi

echo "PASS: Healthcheck failure and recovery verified."
exit 0

