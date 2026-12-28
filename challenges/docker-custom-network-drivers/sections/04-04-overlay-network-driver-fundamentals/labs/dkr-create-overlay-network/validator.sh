#!/bin/bash
# validator.sh — docker-custom-network-drivers / 04-overlay-network-driver-fundamentals / dkr-create-overlay-network
set -euo pipefail

SWARM_STATE=$(docker info --format '{{.Swarm.LocalNodeState}}')
if [ "$SWARM_STATE" != "active" ]; then
  echo "FAIL: Swarm LocalNodeState is '$SWARM_STATE', expected 'active'."
  exit 1
fi

if ! docker network inspect drv-overlay-net >/dev/null 2>&1; then
  echo "FAIL: Network 'drv-overlay-net' does not exist."
  exit 1
fi

DRV=$(docker network inspect drv-overlay-net --format '{{.Driver}}')
SCOPE=$(docker network inspect drv-overlay-net --format '{{.Scope}}')
ATT=$(docker network inspect drv-overlay-net --format '{{.Attachable}}')

if [ "$DRV" != "overlay" ] || [ "$SCOPE" != "swarm" ] || [ "$ATT" != "true" ]; then
  echo "FAIL: Expected driver=overlay, scope=swarm, attachable=true, got driver='$DRV' scope='$SCOPE' attachable='$ATT'."
  exit 1
fi

echo "PASS: Attachable overlay network created."
exit 0

