#!/bin/bash
# validator.sh — docker-bridge-networking / 02-default-and-user-defined-bridges / dkr-create-user-defined-bridge
set -euo pipefail

if ! docker network inspect br-app-net >/dev/null 2>&1; then
  echo "FAIL: Network 'br-app-net' does not exist."
  exit 1
fi

DRV=$(docker network inspect br-app-net --format '{{.Driver}}')
if [ "$DRV" != "bridge" ]; then
  echo "FAIL: Expected driver 'bridge', got '$DRV'."
  exit 1
fi

TIER=$(docker network inspect br-app-net --format '{{index .Labels "tier"}}')
if [ "$TIER" != "app" ]; then
  echo "FAIL: Expected label tier='app' on br-app-net, got '$TIER'."
  exit 1
fi

echo "PASS: User-defined bridge 'br-app-net' created."
exit 0

