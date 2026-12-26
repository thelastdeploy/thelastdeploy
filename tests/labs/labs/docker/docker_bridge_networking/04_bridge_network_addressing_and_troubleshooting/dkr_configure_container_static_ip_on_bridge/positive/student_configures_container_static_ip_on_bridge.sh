#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Static IP on Bridge
# Module: docker-bridge-networking
# Section: 04-bridge-network-addressing-and-troubleshooting
# Lab ID: dkr-configure-container-static-ip-on-bridge
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-static-ip-on-bridge"

# Step 1: Run br-static-box with static IP 172.29.0.50 on br-static-net
student_exec \
  --step-name "Run br-static-box with static IP 172.29.0.50" \
  --cmd "docker run -d --name br-static-box --network br-static-net --ip 172.29.0.50 alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Verify assigned IP inside container
student_exec \
  --step-name "Verify static IP assignment on br-static-box" \
  --cmd "docker inspect br-static-box --format '{{json .NetworkSettings.Networks}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "172.29.0.50"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container static IP 172.29.0.50 configured on br-static-net."

