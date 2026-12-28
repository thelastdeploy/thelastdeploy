#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 04-container-connectivity-testing / dkr-investigate-unreachable-container-service
set -euo pipefail

if ! docker inspect port-unpub-web >/dev/null 2>&1 || [ "$(docker inspect port-unpub-web --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-unpub-web' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-unpub-web --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostPort=="8083")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp published on host port 8083 for 'port-unpub-web'."
  exit 1
fi

if ! curl -sf http://localhost:8083 >/dev/null; then
  echo "FAIL: http://localhost:8083 is not responding."
  exit 1
fi

echo "PASS: Unreachable service fixed by publishing port 8083:80."
exit 0

