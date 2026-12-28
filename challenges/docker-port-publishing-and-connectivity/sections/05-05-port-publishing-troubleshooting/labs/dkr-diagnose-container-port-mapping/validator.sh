#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 05-port-publishing-troubleshooting / dkr-diagnose-container-port-mapping
set -euo pipefail

if ! docker inspect port-wrong-map >/dev/null 2>&1 || [ "$(docker inspect port-wrong-map --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-wrong-map' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-wrong-map --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostPort=="8084")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp mapped to host port 8084."
  exit 1
fi

if ! curl -sf http://localhost:8084 >/dev/null; then
  echo "FAIL: http://localhost:8084 is not responding."
  exit 1
fi

echo "PASS: Container port mapping diagnosed and fixed."
exit 0

