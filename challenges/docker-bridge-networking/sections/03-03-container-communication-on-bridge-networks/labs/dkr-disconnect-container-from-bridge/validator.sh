#!/bin/bash
# validator.sh — docker-bridge-networking / 03-container-communication-on-bridge-networks / dkr-disconnect-container-from-bridge
set -euo pipefail

if ! docker inspect br-migrating >/dev/null 2>&1 || [ "$(docker inspect br-migrating --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'br-migrating' must exist and be running."
  exit 1
fi

NETS=$(docker inspect br-migrating --format '{{json .NetworkSettings.Networks}}')
if echo "$NETS" | jq -e 'has("br-old-net")' >/dev/null 2>&1; then
  echo "FAIL: 'br-migrating' is still connected to 'br-old-net'."
  exit 1
fi

if ! echo "$NETS" | jq -e 'has("br-new-net")' >/dev/null 2>&1; then
  echo "FAIL: 'br-migrating' must remain connected to 'br-new-net'."
  exit 1
fi

echo "PASS: Container disconnected from 'br-old-net' while remaining on 'br-new-net'."
exit 0

