#!/bin/bash
# validator.sh — docker-compose-development-workflows / 03-development-specific-configuration / dkr-create-compose-development-override
set -euo pipefail

CID=$(docker compose -p cdw-ovr ps -q api 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'api' in 'cdw-ovr' is not running."
  exit 1
fi

ENVS=$(docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_ENV=development' || ! echo "$ENVS" | grep -qx 'DEBUG=true'; then
  echo "FAIL: Expected APP_ENV=development and DEBUG=true on 'api'."
  exit 1
fi

echo "PASS: Compose development override applied."
exit 0

