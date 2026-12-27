#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Host Network Configuration
# Module: docker-custom-network-drivers
# Section: 06-network-driver-troubleshooting
# Lab ID: dkr-diagnose-host-network-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-host-network-configuration"

# Step 1: Start drv-bridge-web on default bridge publishing 8096:80
student_exec \
  --step-name "Start drv-bridge-web on bridge network publishing 8096:80" \
  --cmd "docker run -d --name drv-bridge-web -p 8096:80 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify both host (80) and bridge (8096) services respond
student_exec \
  --step-name "Verify both http://localhost:80 and http://localhost:8096 respond" \
  --cmd "curl -sf http://localhost:80 >/dev/null && curl -sf http://localhost:8096" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host and bridge containers running without port conflict."

