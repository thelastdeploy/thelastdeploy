#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Fixes Container Service Binding Issues
# Module: docker-port-publishing-and-connectivity
# Section: 05-port-publishing-troubleshooting
# Lab ID: dkr-fix-container-service-binding-issues
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-fix-container-service-binding-issues"

# Step 1: Inspect listening address inside port-loopback-svc
student_exec \
  --step-name "Inspect listening socket inside port-loopback-svc" \
  --cmd "docker exec port-loopback-svc netstat -tuln" \
  --expect-exit-code 0 \
  --expect-stdout-contains "127.0.0.1:8080"

# Step 2: Recreate port-loopback-svc binding nc to 0.0.0.0:8080
student_exec \
  --step-name "Recreate port-loopback-svc listening on 0.0.0.0:8080" \
  --cmd "docker rm -f port-loopback-svc && docker run -d --name port-loopback-svc -p 8086:8080 alpine:3.18.5 sh -c 'while true; do nc -l -p 8080 -s 0.0.0.0; done' && sleep 1" \
  --expect-exit-code 0

# Step 3: Verify TCP reachability on 127.0.0.1:8086
student_exec \
  --step-name "Verify host TCP reachability on 127.0.0.1:8086" \
  --cmd "timeout 2 bash -c '</dev/tcp/127.0.0.1/8086'" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container service binding fixed to 0.0.0.0."

