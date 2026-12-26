#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Maps Host and Container Ports
# Module: docker-port-publishing-and-connectivity
# Section: 02-publishing-container-ports
# Lab ID: dkr-map-host-and-container-ports
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-map-host-and-container-ports"

# Step 1: Run detached nginx:alpine container mapping host port 9090 to 80
student_exec \
  --step-name "Run port-mapped-web mapping host port 9090 to container port 80" \
  --cmd "docker run -d --name port-mapped-web -p 9090:80 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify HTTP connectivity on localhost:9090
student_exec \
  --step-name "Verify HTTP response on http://localhost:9090" \
  --cmd "curl -sf http://localhost:9090" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host port 9090 mapped to container port 80."

