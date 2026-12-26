#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Unreachable Container Service
# Module: docker-port-publishing-and-connectivity
# Section: 04-container-connectivity-testing
# Lab ID: dkr-investigate-unreachable-container-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-unreachable-container-service"

# Step 1: Inspect port-unpub-web to see no host ports are published
student_exec \
  --step-name "Inspect published ports for port-unpub-web" \
  --cmd "docker port port-unpub-web" \
  --expect-exit-code 0

# Step 2: Remove unpublished container and recreate with -p 8083:80
student_exec \
  --step-name "Recreate port-unpub-web with published port 8083:80" \
  --cmd "docker rm -f port-unpub-web && docker run -d --name port-unpub-web -p 8083:80 nginx:alpine" \
  --expect-exit-code 0

# Step 3: Verify HTTP response on localhost:8083
student_exec \
  --step-name "Verify HTTP response on http://localhost:8083" \
  --cmd "curl -sf http://localhost:8083" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unreachable service fixed by publishing port 8083:80."

