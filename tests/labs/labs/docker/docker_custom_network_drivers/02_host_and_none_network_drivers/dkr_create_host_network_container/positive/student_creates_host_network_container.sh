#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Host Network Container
# Module: docker-custom-network-drivers
# Section: 02-host-and-none-network-drivers
# Lab ID: dkr-create-host-network-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-host-network-container"

# Step 1: Run nginx:alpine with --network host
student_exec \
  --step-name "Run drv-host-web using --network host" \
  --cmd "docker run -d --name drv-host-web --network host nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify HTTP response directly on host port 80
student_exec \
  --step-name "Verify HTTP response on http://localhost:80" \
  --cmd "curl -sf http://localhost:80" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host-networked container running and serving on port 80."

