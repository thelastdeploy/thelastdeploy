#!/bin/bash
# validator.sh — docker-custom-network-drivers / 02-host-and-none-network-drivers / dkr-run-container-without-network-access
set -euo pipefail

if ! docker inspect drv-isolated >/dev/null 2>&1 || [ "$(docker inspect drv-isolated --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'drv-isolated' must exist and be running."
  exit 1
fi

MODE=$(docker inspect drv-isolated --format '{{.HostConfig.NetworkMode}}')
if [ "$MODE" != "none" ]; then
  echo "FAIL: Expected NetworkMode='none', got '$MODE'."
  exit 1
fi

if docker exec drv-isolated ip link show eth0 >/dev/null 2>&1; then
  echo "FAIL: Unexpected eth0 interface found inside 'drv-isolated'."
  exit 1
fi

echo "PASS: Container running with --network none."
exit 0

