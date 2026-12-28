#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 03-port-binding-and-exposure-controls / dkr-bind-published-port-to-specific-interface
set -euo pipefail

if ! docker inspect port-local-only >/dev/null 2>&1 || [ "$(docker inspect port-local-only --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-local-only' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-local-only --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostIp=="127.0.0.1" and .HostPort=="8085")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp bound specifically to 127.0.0.1:8085."
  exit 1
fi

if ! curl -sf http://127.0.0.1:8085 >/dev/null; then
  echo "FAIL: http://127.0.0.1:8085 is not responding."
  exit 1
fi

echo "PASS: Container port bound to loopback interface 127.0.0.1:8085."
exit 0

