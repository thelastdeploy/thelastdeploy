#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 05-restart-and-failure-behavior / dkr-investigate-dependent-service-failure
set -euo pipefail

FILE="$HOME/cdh-labs/dep_failure.txt"

DB_ID=$(docker compose -p cdh-dep-fail ps -q db 2>/dev/null || true)
if [ -z "$DB_ID" ] || [ "$(docker inspect "$DB_ID" --format '{{.State.Health.Status}}' 2>/dev/null || true)" != "unhealthy" ]; then
  echo "FAIL: Service 'db' must be in 'unhealthy' state."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

DH=$(grep -E '^db_health=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
AR=$(grep -E '^api_restarted_by_compose=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$DH" != "unhealthy" ] || [ "$AR" != "no" ]; then
  echo "FAIL: Expected db_health=unhealthy and api_restarted_by_compose=no in $FILE."
  exit 1
fi

echo "PASS: Dependent service runtime failure behavior verified."
exit 0

