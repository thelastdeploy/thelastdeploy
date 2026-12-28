#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 03-healthchecks-and-health-status / dkr-inspect-compose-service-health-status
set -euo pipefail

FILE="$HOME/cdh-labs/health_inspect.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ST=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
FS=$(grep -E '^failing_streak=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ST" != "healthy" ] || [ "$FS" != "0" ]; then
  echo "FAIL: Expected status=healthy and failing_streak=0 in $FILE."
  exit 1
fi

echo "PASS: Compose service health status inspected."
exit 0

