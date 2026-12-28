#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 03-service-environment-configuration / dkr-pass-host-environment-variables-to-service
set -euo pipefail

CID=$(docker compose -p ce-passthrough ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in project 'ce-passthrough' is not running."
  exit 1
fi

ENVS=$(docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'HOST_TOKEN=xyz-999'; then
  echo "FAIL: Expected HOST_TOKEN=xyz-999 inside container 'app'."
  exit 1
fi

echo "PASS: Host environment variable passed through to service."
exit 0

