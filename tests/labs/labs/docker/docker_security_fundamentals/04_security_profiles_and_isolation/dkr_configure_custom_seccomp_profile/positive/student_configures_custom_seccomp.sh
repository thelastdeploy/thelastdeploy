#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Custom Seccomp Profile
# Module: docker-security-fundamentals
# Section: 04-security-profiles-and-isolation
# Lab ID: dkr-configure-custom-seccomp-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-custom-seccomp-profile"

# Step 1: Run sec-custom-seccomp with custom Seccomp JSON profile
student_exec \
  --step-name "Run sec-custom-seccomp with seccomp-deny-mkdir.json" \
  --cmd "docker run -d --name sec-custom-seccomp --security-opt seccomp=\$HOME/sec-labs/custom-seccomp/seccomp-deny-mkdir.json alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify mkdir is blocked inside sec-custom-seccomp
student_exec \
  --step-name "Confirm mkdir is blocked inside sec-custom-seccomp" \
  --cmd "docker exec sec-custom-seccomp mkdir /tmp/testdir" \
  --expect-exit-code 1

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom Seccomp profile active and blocking mkdir/mkdirat."

