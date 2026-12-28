#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 02-publishing-container-ports / dkr-publish-container-port
set -euo pipefail

if ! docker inspect port-web-80 >/dev/null 2>&1 || [ "$(docker inspect port-web-80 --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-web-80' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-web-80 --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostPort=="8080")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp mapped to host port 8080 on 'port-web-80'."
  exit 1
fi

if ! curl -sf http://localhost:8080 >/dev/null; then
  echo "FAIL: http://localhost:8080 is not responding."
  exit 1
fi

echo "PASS: Container port 80 published on host port 8080."
exit 0

