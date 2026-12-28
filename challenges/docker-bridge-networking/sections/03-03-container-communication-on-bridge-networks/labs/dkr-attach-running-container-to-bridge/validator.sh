#!/bin/bash
# validator.sh — docker-bridge-networking / 03-container-communication-on-bridge-networks / dkr-attach-running-container-to-bridge
set -euo pipefail

if ! docker inspect br-standalone --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("br-target-net")' >/dev/null 2>&1; then
  echo "FAIL: 'br-standalone' is not attached to 'br-target-net'."
  exit 1
fi

if ! docker exec br-standalone wget -qO- http://br-backend >/dev/null 2>&1; then
  echo "FAIL: 'br-standalone' cannot reach 'http://br-backend'."
  exit 1
fi

echo "PASS: Running container attached to 'br-target-net'."
exit 0

