#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Container Device Access
# Module: docker-container-hardening
# Section: 05-container-isolation-and-host-protection
# Lab ID: dkr-harden-restrict-device-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-harden-restrict-device-access"

# Step 1: Recreate hrd-dev-risk without --device mappings
student_exec \
  --step-name "Recreate hrd-dev-risk without --device flags" \
  --cmd "docker rm -f hrd-dev-risk && docker run -d --name hrd-dev-risk alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify HostConfig.Devices count is 0
student_exec \
  --step-name "Verify HostConfig.Devices count is 0" \
  --cmd "docker inspect --format '{{len .HostConfig.Devices}}' hrd-dev-risk" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Device mappings removed from 'hrd-dev-risk'."

