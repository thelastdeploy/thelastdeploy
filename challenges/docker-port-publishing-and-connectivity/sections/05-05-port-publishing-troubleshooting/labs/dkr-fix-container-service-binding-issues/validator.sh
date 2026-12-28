#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 05-port-publishing-troubleshooting / dkr-fix-container-service-binding-issues
set -euo pipefail

if ! docker inspect port-loopback-svc >/dev/null 2>&1 || [ "$(docker inspect port-loopback-svc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-loopback-svc' must exist and be running."
  exit 1
fi

if ! timeout 2 bash -c '</dev/tcp/127.0.0.1/8086' 2>/dev/null; then
  echo "FAIL: Host port 8086 is still not reachable (ensure service inside container binds to 0.0.0.0:8080)."
  exit 1
fi

echo "PASS: Container service binding fixed to 0.0.0.0."
exit 0

