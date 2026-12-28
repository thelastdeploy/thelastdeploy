#!/bin/bash
# validator.sh — docker-custom-network-drivers / 03-macvlan-and-ipvlan-drivers / dkr-create-macvlan-network
set -euo pipefail

if ! docker network inspect drv-macvlan-net >/dev/null 2>&1; then
  echo "FAIL: Network 'drv-macvlan-net' does not exist."
  exit 1
fi

DRV=$(docker network inspect drv-macvlan-net --format '{{.Driver}}')
PARENT=$(docker network inspect drv-macvlan-net --format '{{index .Options "parent"}}')
SUBNET=$(docker network inspect drv-macvlan-net --format '{{(index .IPAM.Config 0).Subnet}}')

if [ "$DRV" != "macvlan" ] || [ "$PARENT" != "eth0" ] || [ "$SUBNET" != "192.168.50.0/24" ]; then
  echo "FAIL: Expected driver=macvlan, parent=eth0, subnet=192.168.50.0/24, got driver='$DRV' parent='$PARENT' subnet='$SUBNET'."
  exit 1
fi

echo "PASS: macvlan network created and configured."
exit 0

