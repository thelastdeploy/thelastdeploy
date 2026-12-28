#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 03-service-environment-configuration / dkr-configure-service-environment-variables
set -euo pipefail

CID=$(docker compose -p ce-svc-env ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in project 'ce-svc-env' is not running."
  exit 1
fi

ENVS=$(docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'LOG_LEVEL=info' || ! echo "$ENVS" | grep -qx 'PORT=8080'; then
  echo "FAIL: Expected LOG_LEVEL=info and PORT=8080 inside container 'app'."
  exit 1
fi

echo "PASS: Service environment variables configured."
exit 0

