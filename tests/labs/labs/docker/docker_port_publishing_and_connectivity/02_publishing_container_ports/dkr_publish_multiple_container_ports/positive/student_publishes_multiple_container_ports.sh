#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Publishes Multiple Container Ports
# Module: docker-port-publishing-and-connectivity
# Section: 02-publishing-container-ports
# Lab ID: dkr-publish-multiple-container-ports
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-publish-multiple-container-ports"

# Step 1: Run detached alpine container publishing 8081:80 and 8443:443
student_exec \
  --step-name "Run port-multi-svc publishing 8081:80 and 8443:443" \
  --cmd "docker run -d --name port-multi-svc -p 8081:80 -p 8443:443 alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Inspect published ports
student_exec \
  --step-name "Verify published port mappings with docker port" \
  --cmd "docker port port-multi-svc" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8081"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multiple container ports published."

