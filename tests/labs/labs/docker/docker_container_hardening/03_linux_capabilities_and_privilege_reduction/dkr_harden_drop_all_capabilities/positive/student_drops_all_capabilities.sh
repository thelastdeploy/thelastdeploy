#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Drops All Container Capabilities
# Module: docker-container-hardening
# Section: 03-linux-capabilities-and-privilege-reduction
# Lab ID: dkr-harden-drop-all-capabilities
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-harden-drop-all-capabilities"

# Step 1: Start hrd-cap-zero with --cap-drop=ALL and no-new-privileges:true
student_exec \
  --step-name "Run hrd-cap-zero with --cap-drop=ALL and no-new-privileges" \
  --cmd "docker run -d --name hrd-cap-zero --cap-drop=ALL --security-opt no-new-privileges:true alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify CapEff is zeroed
student_exec \
  --step-name "Verify CapEff is 0000000000000000" \
  --cmd "docker exec hrd-cap-zero grep '^CapEff:' /proc/self/status" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0000000000000000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'hrd-cap-zero' running with all capabilities dropped."

