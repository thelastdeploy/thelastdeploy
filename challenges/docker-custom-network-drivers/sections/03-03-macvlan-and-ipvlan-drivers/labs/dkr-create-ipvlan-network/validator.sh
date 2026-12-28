#!/bin/bash
# validator.sh — docker-custom-network-drivers / 03-macvlan-and-ipvlan-drivers / dkr-create-ipvlan-network
set -euo pipefail

if ! docker network inspect drv-ipvlan-net >/dev/null 2>&1; then
  echo "FAIL: Network 'drv-ipvlan-net' does not exist."
  exit 1
fi

DRV=$(docker network inspect drv-ipvlan-net --format '{{.Driver}}')
PARENT=$(docker network inspect drv-ipvlan-net --format '{{index .Options "parent"}}')
MODE=$(docker network inspect drv-ipvlan-net --format '{{index .Options "ipvlan_mode"}}')
SUBNET=$(docker network inspect drv-ipvlan-net --format '{{(index .IPAM.Config 0).Subnet}}')

if [ "$DRV" != "ipvlan" ] || [ "$PARENT" != "eth0" ] || [ "$MODE" != "l2" ] || [ "$SUBNET" != "192.168.60.0/24" ]; then
  echo "FAIL: Expected driver=ipvlan, parent=eth0, ipvlan_mode=l2, subnet=192.168.60.0/24."
  exit 1
fi

echo "PASS: ipvlan network created in l2 mode."
exit 0

