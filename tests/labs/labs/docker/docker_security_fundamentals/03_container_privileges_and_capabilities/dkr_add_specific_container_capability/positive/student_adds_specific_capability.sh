#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Adds Specific Container Capability
# Module: docker-security-fundamentals
# Section: 03-container-privileges-and-capabilities
# Lab ID: dkr-add-specific-container-capability
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-add-specific-container-capability"

# Step 1: Run sec-net-bind with --cap-drop=ALL --cap-add=NET_BIND_SERVICE
student_exec \
  --step-name "Run sec-net-bind with minimal NET_BIND_SERVICE capability" \
  --cmd "docker run -d --name sec-net-bind --cap-drop=ALL --cap-add=NET_BIND_SERVICE alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect CapDrop and CapAdd
student_exec \
  --step-name "Verify CapDrop and CapAdd on sec-net-bind" \
  --cmd "docker inspect --format '{{.HostConfig.CapDrop}} {{.HostConfig.CapAdd}}' sec-net-bind" \
  --expect-exit-code 0 \
  --expect-stdout-contains "NET_BIND_SERVICE"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'sec-net-bind' running with least-privilege NET_BIND_SERVICE capability."

