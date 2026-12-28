#!/bin/bash
# validator.sh — docker-bridge-networking / 03-container-communication-on-bridge-networks / dkr-connect-containers-through-bridge-network
set -euo pipefail

if ! docker network inspect br-mesh >/dev/null 2>&1; then
  echo "FAIL: Network 'br-mesh' does not exist."
  exit 1
fi

for c in br-api br-client; do
  if ! docker inspect "$c" >/dev/null 2>&1 || [ "$(docker inspect "$c" --format '{{.State.Running}}')" != "true" ]; then
    echo "FAIL: Container '$c' must exist and be running."
    exit 1
  fi
  if ! docker inspect "$c" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("br-mesh")' >/dev/null 2>&1; then
    echo "FAIL: Container '$c' is not attached to 'br-mesh'."
    exit 1
  fi
done

if ! docker exec br-client wget -qO- http://br-api >/dev/null 2>&1; then
  echo "FAIL: 'br-client' cannot reach 'http://br-api' over 'br-mesh'."
  exit 1
fi

echo "PASS: Containers connected and communicating over 'br-mesh'."
exit 0

