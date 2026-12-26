#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Disconnects Container From Bridge
# Module: docker-bridge-networking
# Section: 03-container-communication-on-bridge-networks
# Lab ID: dkr-disconnect-container-from-bridge
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-disconnect-container-from-bridge"

# Step 1: Disconnect br-migrating from br-old-net
student_exec \
  --step-name "Disconnect br-migrating from br-old-net" \
  --cmd "docker network disconnect br-old-net br-migrating" \
  --expect-exit-code 0

# Step 2: Verify br-migrating remains attached only to br-new-net
student_exec \
  --step-name "Verify network memberships on br-migrating" \
  --cmd "docker inspect br-migrating --format '{{json .NetworkSettings.Networks}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "br-new-net"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container disconnected from 'br-old-net' while remaining on 'br-new-net'."

