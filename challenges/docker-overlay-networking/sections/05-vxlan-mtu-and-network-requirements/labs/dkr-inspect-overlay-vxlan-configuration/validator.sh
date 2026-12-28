#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/vxlan-cfg/vxlan.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VNI=$(docker network inspect -f '{{index .Options "com.docker.network.driver.overlay.vxlanid_list"}}' on-vxlan-net 2>/dev/null || true)
if [[ -z "$VNI" ]]; then
  echo "FAIL: Could not read VXLAN ID for on-vxlan-net."
  exit 1
fi

grep -q "^NETWORK=on-vxlan-net$" "$OUT" || { echo "FAIL: NETWORK=on-vxlan-net missing"; exit 1; }
grep -q "^VXLAN_ID=$VNI$" "$OUT" || { echo "FAIL: VXLAN_ID mismatch (expected $VNI)"; exit 1; }

echo "PASS: Overlay VXLAN ID inspected."

