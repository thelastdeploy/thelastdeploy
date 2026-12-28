#!/bin/bash
# validator.sh — docker-compose-development-workflows / 03-development-specific-configuration / dkr-configure-development-debug-ports
set -euo pipefail

CID=$(docker compose -p cdw-dbg ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cdw-dbg' is not running."
  exit 1
fi

PORTS=$(docker inspect "$CID" --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["9229/tcp"][]? | select(.HostIp=="127.0.0.1" and .HostPort=="9229")' >/dev/null 2>&1; then
  echo "FAIL: Expected 9229/tcp bound to 127.0.0.1:9229 on 'app'."
  exit 1
fi

if ! timeout 2 bash -c '</dev/tcp/127.0.0.1/9229' 2>/dev/null; then
  echo "FAIL: Debug port 127.0.0.1:9229 is not reachable."
  exit 1
fi

echo "PASS: Loopback debug port 127.0.0.1:9229 configured."
exit 0

