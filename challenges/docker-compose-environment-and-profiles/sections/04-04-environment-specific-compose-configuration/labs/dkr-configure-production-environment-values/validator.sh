#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 04-environment-specific-compose-configuration / dkr-configure-production-environment-values
set -euo pipefail

CID=$(docker compose -p ce-prod ps -q api 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'api' in project 'ce-prod' is not running."
  exit 1
fi

ENVS=$(docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_ENV=production' || ! echo "$ENVS" | grep -qx 'LOG_LEVEL=warn'; then
  echo "FAIL: Expected APP_ENV=production and LOG_LEVEL=warn in 'ce-prod' api container."
  exit 1
fi

RST=$(docker inspect "$CID" --format '{{.HostConfig.RestartPolicy.Name}}')
if [ "$RST" != "always" ]; then
  echo "FAIL: Expected RestartPolicy 'always', got '$RST'."
  exit 1
fi

echo "PASS: Production environment values applied."
exit 0

