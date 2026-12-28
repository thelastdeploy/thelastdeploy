#!/bin/bash
# validator.sh — docker-custom-network-drivers / 03-macvlan-and-ipvlan-drivers / dkr-compare-macvlan-and-ipvlan-behavior
set -euo pipefail

FILE="$HOME/drv-labs/mac_vs_ip.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

MAC_U=$(grep -E '^macvlan_unique_mac=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
IP_S=$(grep -E '^ipvlan_shares_parent_mac=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$MAC_U" != "yes" ] || [ "$IP_S" != "yes" ]; then
  echo "FAIL: Expected macvlan_unique_mac=yes and ipvlan_shares_parent_mac=yes in $FILE."
  exit 1
fi

echo "PASS: macvlan and ipvlan MAC behavior compared."
exit 0

