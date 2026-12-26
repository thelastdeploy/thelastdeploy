#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Disables Container Logging
# Module: docker-logging-drivers
# Section: 02-built-in-logging-drivers
# Lab ID: dkr-disable-container-logging
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-disable-container-logging"

# Step 1: Start log-disabled-app with --log-driver=none
student_exec \
  --step-name "Run log-disabled-app with --log-driver=none" \
  --cmd "docker run -d --name log-disabled-app --log-driver=none alpine:3.18.5 sh -c 'echo should-not-be-logged; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify docker logs refuses to read logs for none driver
student_exec \
  --step-name "Verify docker logs fails for none driver" \
  --cmd "docker logs log-disabled-app" \
  --expect-exit-code 1

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'log-disabled-app' running with --log-driver=none."

