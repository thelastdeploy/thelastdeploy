#!/bin/bash
# validator.sh — docker-bridge-networking / 04-bridge-network-addressing-and-troubleshooting / dkr-configure-bridge-network-subnet
set -euo pipefail

if ! docker network inspect br-custom-cidr >/dev/null 2>&1; then
  echo "FAIL: Network 'br-custom-cidr' does not exist."
  exit 1
fi

SUB=$(docker network inspect br-custom-cidr --format '{{(index .IPAM.Config 0).Subnet}}')
GW=$(docker network inspect br-custom-cidr --format '{{(index .IPAM.Config 0).Gateway}}')

if [ "$SUB" != "172.28.0.0/24" ] || [ "$GW" != "172.28.0.1" ]; then
  echo "FAIL: Expected subnet=172.28.0.0/24 and gateway=172.28.0.1, got subnet='$SUB' gateway='$GW'."
  exit 1
fi

echo "PASS: Custom bridge subnet and gateway configured."
exit 0

