#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Minimizes Container Network Exposure
# Module: docker-container-hardening
# Section: 06-network-and-secret-exposure-hardening
# Lab ID: dkr-minimize-container-network-exposure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-minimize-container-network-exposure"

# Step 1: Start hrd-offline-worker with --network=none
student_exec \
  --step-name "Run hrd-offline-worker with --network=none" \
  --cmd "docker run -d --name hrd-offline-worker --network=none alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify NetworkMode is none
student_exec \
  --step-name "Verify NetworkMode is none" \
  --cmd "docker inspect --format '{{.HostConfig.NetworkMode}}' hrd-offline-worker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "none"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Offline worker running with --network=none."

