#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Security Options
# Module: docker-security-fundamentals
# Section: 04-security-profiles-and-isolation
# Lab ID: dkr-configure-container-security-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-security-options"

# Step 1: Start sec-opts-hardened with no-new-privileges:true and --cap-drop=ALL
student_exec \
  --step-name "Run sec-opts-hardened with no-new-privileges and --cap-drop=ALL" \
  --cmd "docker run -d --name sec-opts-hardened --security-opt no-new-privileges:true --cap-drop=ALL alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify NoNewPrivs is 1 inside sec-opts-hardened
student_exec \
  --step-name "Verify NoNewPrivs is 1" \
  --cmd "docker exec sec-opts-hardened grep '^NoNewPrivs:' /proc/self/status" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container hardened with no-new-privileges:true and --cap-drop=ALL."

