#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Macvlan Network
# Module: docker-custom-network-drivers
# Section: 03-macvlan-and-ipvlan-drivers
# Lab ID: dkr-create-macvlan-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-macvlan-network"

# Step 1: Create macvlan network drv-macvlan-net
student_exec \
  --step-name "Create macvlan network drv-macvlan-net" \
  --cmd "docker network create -d macvlan --subnet 192.168.50.0/24 --gateway 192.168.50.1 -o parent=eth0 drv-macvlan-net" \
  --expect-exit-code 0

# Step 2: Inspect created macvlan network
student_exec \
  --step-name "Verify drv-macvlan-net driver and parent option" \
  --cmd "docker network inspect drv-macvlan-net --format '{{.Driver}} {{index .Options \"parent\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "macvlan eth0"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: macvlan network created and configured."

