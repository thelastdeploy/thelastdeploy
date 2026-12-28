#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 03-service-environment-configuration / dkr-compare-env-file-and-service-env-settings
set -euo pipefail

FILE="$HOME/ce-labs/cmp_env.txt"

if ! docker compose -p ce-cmp-env ps -q app >/dev/null 2>&1; then
  echo "FAIL: Service 'app' in project 'ce-cmp-env' is not running."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

SRC=$(grep -E '^src=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
DB=$(grep -E '^db_name=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$SRC" != "compose_override" ] || [ "$DB" != "appdb" ]; then
  echo "FAIL: Expected src=compose_override and db_name=appdb in $FILE."
  exit 1
fi

echo "PASS: env_file vs environment precedence verified."
exit 0

