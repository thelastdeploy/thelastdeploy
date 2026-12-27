#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Attaches Running Container to Bridge
# Module: docker-bridge-networking
# Section: 03-container-communication-on-bridge-networks
# Lab ID: dkr-attach-running-container-to-bridge
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-attach-running-container-to-bridge"

# Step 1: Attach running br-standalone container to br-target-net
student_exec \
  --step-name "Connect running br-standalone container to br-target-net" \
  --cmd "docker network connect br-target-net br-standalone" \
  --expect-exit-code 0

# Step 2: Verify HTTP connectivity from br-standalone to br-backend
student_exec \
  --step-name "Verify br-standalone can reach http://br-backend" \
  --cmd "docker exec br-standalone wget -qO- http://br-backend" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Running container attached to 'br-target-net'."

