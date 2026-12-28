#!/bin/bash
# validator.sh — docker-custom-network-drivers / 06-network-driver-troubleshooting / dkr-investigate-macvlan-network-issues
set -euo pipefail

if ! docker network inspect drv-mac-fixed >/dev/null 2>&1; then
  echo "FAIL: Network 'drv-mac-fixed' does not exist."
  exit 1
fi

DRV=$(docker network inspect drv-mac-fixed --format '{{.Driver}}')
PARENT=$(docker network inspect drv-mac-fixed --format '{{index .Options "parent"}}')
SUBNET=$(docker network inspect drv-mac-fixed --format '{{(index .IPAM.Config 0).Subnet}}')

if [ "$DRV" != "macvlan" ] || [ "$PARENT" != "eth0" ] || [ "$SUBNET" != "192.168.70.0/24" ]; then
  echo "FAIL: Expected driver=macvlan, parent=eth0, subnet=192.168.70.0/24."
  exit 1
fi

echo "PASS: macvlan parent interface issue resolved."
exit 0

