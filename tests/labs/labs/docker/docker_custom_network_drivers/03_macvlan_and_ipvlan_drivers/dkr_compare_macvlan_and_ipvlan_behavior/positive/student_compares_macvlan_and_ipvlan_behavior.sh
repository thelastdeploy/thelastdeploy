#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Macvlan and IPvlan Behavior
# Module: docker-custom-network-drivers
# Section: 03-macvlan-and-ipvlan-drivers
# Lab ID: dkr-compare-macvlan-and-ipvlan-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-macvlan-and-ipvlan-behavior"

# Step 1: Compare parent and container MAC addresses for macvlan and ipvlan
student_exec \
  --step-name "Compare dummy0/dummy1 MACs with drv-mac-box and drv-ip-box" \
  --cmd "mkdir -p \"\$HOME/drv-labs\" && D0=\$(cat /sys/class/net/dummy0/address) && M0=\$(docker exec drv-mac-box cat /sys/class/net/eth0/address) && D1=\$(cat /sys/class/net/dummy1/address) && I1=\$(docker exec drv-ip-box cat /sys/class/net/eth0/address) && { if [ \"\$D0\" != \"\$M0\" ]; then echo macvlan_unique_mac=yes; else echo macvlan_unique_mac=no; fi; if [ \"\$D1\" = \"\$I1\" ]; then echo ipvlan_shares_parent_mac=yes; else echo ipvlan_shares_parent_mac=no; fi; } > \"\$HOME/drv-labs/mac_vs_ip.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify mac_vs_ip.txt
student_exec \
  --step-name "Verify mac_vs_ip.txt contents" \
  --cmd "cat \"\$HOME/drv-labs/mac_vs_ip.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "macvlan_unique_mac=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: macvlan and ipvlan MAC behavior compared."

