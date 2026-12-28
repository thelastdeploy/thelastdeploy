#!/bin/bash
# validator.sh — docker-custom-network-drivers / 06-network-driver-troubleshooting / dkr-diagnose-overlay-network-availability
set -euo pipefail

SWARM_STATE=$(docker info --format '{{.Swarm.LocalNodeState}}')
if [ "$SWARM_STATE" != "active" ]; then
  echo "FAIL: Swarm mode is not active."
  exit 1
fi

if ! docker network inspect drv-fixed-overlay >/dev/null 2>&1; then
  echo "FAIL: Network 'drv-fixed-overlay' does not exist."
  exit 1
fi

DRV=$(docker network inspect drv-fixed-overlay --format '{{.Driver}}')
if [ "$DRV" != "overlay" ]; then
  echo "FAIL: Expected driver 'overlay', got '$DRV'."
  exit 1
fi

echo "PASS: Overlay network availability diagnosed and created."
exit 0

