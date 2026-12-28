#!/bin/bash
# validator.sh — docker-bridge-networking / 04-bridge-network-addressing-and-troubleshooting / dkr-configure-container-static-ip-on-bridge
set -euo pipefail

if ! docker inspect br-static-box >/dev/null 2>&1 || [ "$(docker inspect br-static-box --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'br-static-box' must exist and be running."
  exit 1
fi

IP=$(docker inspect br-static-box --format '{{.NetworkSettings.Networks.br_static_net.IPAddress}}' 2>/dev/null || true)
IP=$(docker inspect br-static-box --format '{{json .NetworkSettings.Networks}}' | jq -r '.["br-static-net"].IPAddress // empty')

if [ "$IP" != "172.29.0.50" ]; then
  echo "FAIL: Expected static IP '172.29.0.50' on 'br-static-net', got '${IP:-<missing>}'."
  exit 1
fi

echo "PASS: Container static IP 172.29.0.50 configured on br-static-net."
exit 0

