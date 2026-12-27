#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Enables Docker at Boot
# Module: docker-installation-and-configuration
# Section: 03-docker-service-management
# Lab ID: dkr-enable-docker-at-boot
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-enable-docker-at-boot"

# Step 1: Check initial boot status
student_exec \
  --step-name "Check docker.service is initially disabled" \
  --cmd "systemctl is-enabled docker.service || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "disabled"

# Step 2: Enable docker.service at boot
student_exec \
  --step-name "Enable docker.service at boot" \
  --cmd "sudo systemctl enable docker.service" \
  --expect-exit-code 0

# Step 3: Self-verify enabled state
student_exec \
  --step-name "Verify docker.service is enabled" \
  --cmd "systemctl is-enabled docker.service" \
  --expect-exit-code 0 \
  --expect-stdout-contains "enabled"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: docker.service is enabled at boot."
