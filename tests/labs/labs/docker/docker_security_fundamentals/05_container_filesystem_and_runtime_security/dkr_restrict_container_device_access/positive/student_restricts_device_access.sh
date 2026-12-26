#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Container Device Access
# Module: docker-security-fundamentals
# Section: 05-container-filesystem-and-runtime-security
# Lab ID: dkr-restrict-container-device-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restrict-container-device-access"

# Step 1: Inspect HostConfig.Devices on sec-dev-risky
student_exec \
  --step-name "Inspect HostConfig.Devices on sec-dev-risky" \
  --cmd "docker inspect --format '{{.HostConfig.Devices}}' sec-dev-risky" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/dev/zero"

# Step 2: Recreate sec-dev-risky without --device or --privileged
student_exec \
  --step-name "Recreate sec-dev-risky without host devices" \
  --cmd "docker rm -f sec-dev-risky && docker run -d --name sec-dev-risky alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host device access removed from 'sec-dev-risky'."

