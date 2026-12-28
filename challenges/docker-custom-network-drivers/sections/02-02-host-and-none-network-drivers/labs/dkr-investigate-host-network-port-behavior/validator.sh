#!/bin/bash
# validator.sh — docker-custom-network-drivers / 02-host-and-none-network-drivers / dkr-investigate-host-network-port-behavior
set -euo pipefail

FILE="$HOME/drv-labs/host_ports.txt"

if ! docker inspect drv-host-nc >/dev/null 2>&1 || [ "$(docker inspect drv-host-nc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'drv-host-nc' must exist and be running."
  exit 1
fi

if [ "$(docker inspect drv-host-nc --format '{{.HostConfig.NetworkMode}}')" != "host" ]; then
  echo "FAIL: 'drv-host-nc' must use '--network host'."
  exit 1
fi

if ! timeout 2 bash -c '</dev/tcp/127.0.0.1/8095' 2>/dev/null; then
  echo "FAIL: Port 8095 is not reachable on 127.0.0.1."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

PM=$(grep -E '^port_mapping_used=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PR=$(grep -E '^host_port_reachable=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$PM" != "no" ] || [ "$PR" != "yes" ]; then
  echo "FAIL: Expected port_mapping_used=no and host_port_reachable=yes in $FILE."
  exit 1
fi

echo "PASS: Host network port behavior verified."
exit 0

