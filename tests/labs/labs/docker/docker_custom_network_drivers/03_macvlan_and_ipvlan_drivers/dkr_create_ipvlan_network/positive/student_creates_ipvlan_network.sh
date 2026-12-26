#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates IPvlan Network
# Module: docker-custom-network-drivers
# Section: 03-macvlan-and-ipvlan-drivers
# Lab ID: dkr-create-ipvlan-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-ipvlan-network"

# Step 1: Create ipvlan network drv-ipvlan-net in l2 mode
student_exec \
  --step-name "Create ipvlan network drv-ipvlan-net in l2 mode" \
  --cmd "docker network create -d ipvlan --subnet 192.168.60.0/24 -o parent=eth0 -o ipvlan_mode=l2 drv-ipvlan-net" \
  --expect-exit-code 0

# Step 2: Inspect created ipvlan network
student_exec \
  --step-name "Verify drv-ipvlan-net driver and ipvlan_mode" \
  --cmd "docker network inspect drv-ipvlan-net --format '{{.Driver}} {{index .Options \"ipvlan_mode\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ipvlan l2"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: ipvlan network created in l2 mode."

