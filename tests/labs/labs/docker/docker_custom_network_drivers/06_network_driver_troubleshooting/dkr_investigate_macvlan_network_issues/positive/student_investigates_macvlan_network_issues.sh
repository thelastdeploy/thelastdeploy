#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Macvlan Network Issues
# Module: docker-custom-network-drivers
# Section: 06-network-driver-troubleshooting
# Lab ID: dkr-investigate-macvlan-network-issues
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-macvlan-network-issues"

# Step 1: Inspect failure note and host interfaces
student_exec \
  --step-name "Read macvlan_issue.txt and list host interfaces" \
  --cmd "cat \"\$HOME/drv-labs/macvlan_issue.txt\" && ip link show" \
  --expect-exit-code 0 \
  --expect-stdout-contains "eth0"

# Step 2: Create drv-mac-fixed with valid parent interface eth0
student_exec \
  --step-name "Create macvlan network drv-mac-fixed with parent=eth0" \
  --cmd "docker network create -d macvlan --subnet 192.168.70.0/24 -o parent=eth0 drv-mac-fixed" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: macvlan parent interface issue resolved."

