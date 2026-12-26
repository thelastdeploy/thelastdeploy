#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-overlay-vxlan-configuration"

student_exec --step-name "Inspect overlay VXLAN ID and save to vxlan.txt" \
  --cmd 'VNI=$(docker network inspect -f "{{index .Options \"com.docker.network.driver.overlay.vxlanid_list\"}}" on-vxlan-net) && printf "NETWORK=on-vxlan-net\nVXLAN_ID=%s\n" "$VNI" > "$HOME/on-labs/vxlan-cfg/vxlan.txt" && cat "$HOME/on-labs/vxlan-cfg/vxlan.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "VXLAN_ID="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay VXLAN ID inspected."

