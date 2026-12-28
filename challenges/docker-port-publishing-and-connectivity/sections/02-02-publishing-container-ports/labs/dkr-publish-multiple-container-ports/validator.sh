#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 02-publishing-container-ports / dkr-publish-multiple-container-ports
set -euo pipefail

if ! docker inspect port-multi-svc >/dev/null 2>&1 || [ "$(docker inspect port-multi-svc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-multi-svc' must exist and be running."
  exit 1
fi

PORTS=$(docker inspect port-multi-svc --format '{{json .NetworkSettings.Ports}}')
if ! echo "$PORTS" | jq -e '.["80/tcp"][]? | select(.HostPort=="8081")' >/dev/null 2>&1; then
  echo "FAIL: Expected 80/tcp mapped to host port 8081."
  exit 1
fi

if ! echo "$PORTS" | jq -e '.["443/tcp"][]? | select(.HostPort=="8443")' >/dev/null 2>&1; then
  echo "FAIL: Expected 443/tcp mapped to host port 8443."
  exit 1
fi

echo "PASS: Multiple container ports published."
exit 0

