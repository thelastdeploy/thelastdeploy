#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 04-health-conditioned-dependencies / dkr-compare-compose-dependency-conditions
set -euo pipefail

FILE="$HOME/cdh-labs/conditions_matrix.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

S=$(grep -E '^waits_for_container_start=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
H=$(grep -E '^waits_for_healthcheck=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
E=$(grep -E '^waits_for_exit_zero=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$S" != "service_started" ] || [ "$H" != "service_healthy" ] || [ "$E" != "service_completed_successfully" ]; then
  echo "FAIL: Expected service_started, service_healthy, and service_completed_successfully in $FILE."
  exit 1
fi

echo "PASS: Compose dependency conditions compared accurately."
exit 0

