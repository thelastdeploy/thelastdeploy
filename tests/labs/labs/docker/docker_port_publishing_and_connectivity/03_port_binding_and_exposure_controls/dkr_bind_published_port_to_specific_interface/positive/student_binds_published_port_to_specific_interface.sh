#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Binds Published Port to Specific Interface
# Module: docker-port-publishing-and-connectivity
# Section: 03-port-binding-and-exposure-controls
# Lab ID: dkr-bind-published-port-to-specific-interface
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-bind-published-port-to-specific-interface"

# Step 1: Run nginx:alpine bound only to 127.0.0.1:8085
student_exec \
  --step-name "Run port-local-only bound to 127.0.0.1:8085:80" \
  --cmd "docker run -d --name port-local-only -p 127.0.0.1:8085:80 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify loopback connectivity
student_exec \
  --step-name "Verify HTTP response on http://127.0.0.1:8085" \
  --cmd "curl -sf http://127.0.0.1:8085" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container port bound to loopback interface 127.0.0.1:8085."

