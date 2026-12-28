#!/bin/bash
# validator.sh — docker-custom-network-drivers / 02-host-and-none-network-drivers / dkr-create-host-network-container
set -euo pipefail

if ! docker inspect drv-host-web >/dev/null 2>&1 || [ "$(docker inspect drv-host-web --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'drv-host-web' must exist and be running."
  exit 1
fi

MODE=$(docker inspect drv-host-web --format '{{.HostConfig.NetworkMode}}')
if [ "$MODE" != "host" ]; then
  echo "FAIL: Expected NetworkMode='host', got '$MODE'."
  exit 1
fi

if ! curl -sf http://localhost:80 >/dev/null; then
  echo "FAIL: http://localhost:80 is not responding."
  exit 1
fi

echo "PASS: Host-networked container running and serving on port 80."
exit 0

