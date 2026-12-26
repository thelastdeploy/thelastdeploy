#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Container Service From Host
# Module: docker-port-publishing-and-connectivity
# Section: 04-container-connectivity-testing
# Lab ID: dkr-test-container-service-from-host
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-container-service-from-host"

# Step 1: Send HTTP request to localhost:8082 and save response body
student_exec \
  --step-name "Fetch HTTP response from http://localhost:8082 and save to http_response.txt" \
  --cmd "mkdir -p \"\$HOME/port-labs\" && curl -s http://localhost:8082 > \"\$HOME/port-labs/http_response.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify response body
student_exec \
  --step-name "Verify http_response.txt contents" \
  --cmd "cat \"\$HOME/port-labs/http_response.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "hello-port-8082"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container HTTP service tested from host."

