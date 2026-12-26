#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Publishes Container Port
# Module: docker-port-publishing-and-connectivity
# Section: 02-publishing-container-ports
# Lab ID: dkr-publish-container-port
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-publish-container-port"

# Step 1: Run detached nginx:alpine container with published port 8080:80
student_exec \
  --step-name "Run port-web-80 publishing host port 8080 to container port 80" \
  --cmd "docker run -d --name port-web-80 -p 8080:80 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify HTTP connectivity on localhost:8080
student_exec \
  --step-name "Verify HTTP response on http://localhost:8080" \
  --cmd "curl -sf http://localhost:8080" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container port 80 published on host port 8080."

