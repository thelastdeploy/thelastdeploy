#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Grants Minimal Container Capability
# Module: docker-container-hardening
# Section: 03-linux-capabilities-and-privilege-reduction
# Lab ID: dkr-harden-grant-minimal-capability
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-harden-grant-minimal-capability"

# Step 1: Start hrd-cap-net with --cap-drop=ALL --cap-add=NET_BIND_SERVICE
student_exec \
  --step-name "Run hrd-cap-net with minimal NET_BIND_SERVICE capability" \
  --cmd "docker run -d --name hrd-cap-net --cap-drop=ALL --cap-add=NET_BIND_SERVICE alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify CapAdd contains NET_BIND_SERVICE
student_exec \
  --step-name "Verify CapDrop and CapAdd on hrd-cap-net" \
  --cmd "docker inspect --format '{{.HostConfig.CapDrop}} {{.HostConfig.CapAdd}}' hrd-cap-net" \
  --expect-exit-code 0 \
  --expect-stdout-contains "NET_BIND_SERVICE"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Minimal NET_BIND_SERVICE capability granted after dropping all others."

