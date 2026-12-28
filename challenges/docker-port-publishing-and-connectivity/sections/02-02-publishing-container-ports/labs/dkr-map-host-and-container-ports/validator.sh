#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 02-publishing-container-ports / dkr-map-host-and-container-ports
set -euo pipefail

if ! docker inspect port-mapped-web >/dev/null 2>&1 || [ "$(docker inspect port-mapped-web --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-mapped-web' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-mapped-web --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostPort=="9090")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp mapped to host port 9090 on 'port-mapped-web'."
  exit 1
fi

if ! curl -sf http://localhost:9090 >/dev/null; then
  echo "FAIL: http://localhost:9090 is not responding."
  exit 1
fi

echo "PASS: Host port 9090 mapped to container port 80."
exit 0

