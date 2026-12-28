#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 04-environment-specific-compose-configuration / dkr-configure-development-environment-values
set -euo pipefail

CID=$(docker compose -p ce-dev ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in project 'ce-dev' is not running."
  exit 1
fi

ENVS=$(docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_ENV=development' || ! echo "$ENVS" | grep -qx 'LOG_LEVEL=debug'; then
  echo "FAIL: Expected APP_ENV=development and LOG_LEVEL=debug in 'ce-dev' web container."
  exit 1
fi

echo "PASS: Development environment values applied."
exit 0

