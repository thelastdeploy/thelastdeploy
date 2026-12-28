#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 06-compose-configuration-reuse-and-extensions / dkr-extend-compose-service-definitions
set -euo pipefail

FILE="$HOME/cmp-labs/extends/compose.yaml"

if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if ! grep -q 'extends:' "$FILE"; then
  echo "FAIL: Expected 'extends:' in $FILE."
  exit 1
fi

CFG_JSON=$(docker compose -f "$FILE" config --format json)
MGD=$(echo "$CFG_JSON" | jq -r '.services.app.labels.managed_by // empty')
APP=$(echo "$CFG_JSON" | jq -r '.services.app.labels.app // empty')

if [ "$MGD" != "compose" ] || [ "$APP" != "billing" ]; then
  echo "FAIL: Expected merged labels managed_by=compose and app=billing on service 'app'."
  exit 1
fi

echo "PASS: Compose service extended from common.yaml."
exit 0

