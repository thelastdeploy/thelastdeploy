#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Container with Custom Seccomp Profile
# Module: docker-container-hardening
# Section: 04-kernel-security-profiles
# Lab ID: dkr-run-container-with-custom-seccomp-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-container-with-custom-seccomp-profile"

# Step 1: Start hrd-seccomp-app with deny-chmod.json profile
student_exec \
  --step-name "Run hrd-seccomp-app with custom Seccomp profile" \
  --cmd "docker run -d --name hrd-seccomp-app --security-opt seccomp=\$HOME/hrd-labs/seccomp-custom/deny-chmod.json alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify chmod is blocked inside hrd-seccomp-app
student_exec \
  --step-name "Verify chmod is blocked inside hrd-seccomp-app" \
  --cmd "docker exec hrd-seccomp-app chmod 777 /tmp" \
  --expect-exit-code 1

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom Seccomp profile active and blocking chmod syscalls."

