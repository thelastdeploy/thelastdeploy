#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Drops Unnecessary Container Capabilities
# Module: docker-security-fundamentals
# Section: 03-container-privileges-and-capabilities
# Lab ID: dkr-drop-unnecessary-container-capabilities
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-drop-unnecessary-container-capabilities"

# Step 1: Start sec-no-caps with --cap-drop=ALL
student_exec \
  --step-name "Run sec-no-caps with --cap-drop=ALL" \
  --cmd "docker run -d --name sec-no-caps --cap-drop=ALL alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify CapEff is zeroed inside sec-no-caps
student_exec \
  --step-name "Verify CapEff is 0000000000000000" \
  --cmd "docker exec sec-no-caps grep '^CapEff:' /proc/self/status" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0000000000000000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'sec-no-caps' running with zero effective capabilities."

