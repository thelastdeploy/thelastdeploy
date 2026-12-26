#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Container Without Network Access
# Module: docker-custom-network-drivers
# Section: 02-host-and-none-network-drivers
# Lab ID: dkr-run-container-without-network-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-container-without-network-access"

# Step 1: Run drv-isolated with --network none
student_exec \
  --step-name "Run drv-isolated with --network none" \
  --cmd "docker run -d --name drv-isolated --network none alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Inspect interfaces inside drv-isolated
student_exec \
  --step-name "Inspect network interfaces inside drv-isolated" \
  --cmd "docker exec drv-isolated ip link" \
  --expect-exit-code 0 \
  --expect-stdout-contains "lo:"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container running with --network none."

