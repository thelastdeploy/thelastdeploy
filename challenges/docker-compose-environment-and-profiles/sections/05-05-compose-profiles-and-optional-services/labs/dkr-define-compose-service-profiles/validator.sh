#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 05-compose-profiles-and-optional-services / dkr-define-compose-service-profiles
set -euo pipefail

FILE="$HOME/ce-labs/profiles/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

RUNNING=$(docker compose -p ce-profiles ps --services --filter status=running)
if ! echo "$RUNNING" | grep -qx 'web'; then
  echo "FAIL: Default service 'web' is not running in 'ce-profiles'."
  exit 1
fi

if echo "$RUNNING" | grep -qx 'debug-tools'; then
  echo "FAIL: Profiled service 'debug-tools' should NOT be running when no profile is activated."
  exit 1
fi

echo "PASS: Compose service profiles defined and default services started."
exit 0

