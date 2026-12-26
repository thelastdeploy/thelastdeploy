#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Non-Blocking Log Delivery
# Module: docker-logging-drivers
# Section: 06-logging-delivery-and-backpressure
# Lab ID: dkr-configure-non-blocking-log-delivery
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-non-blocking-log-delivery"

# Step 1: Start log-nonblock-app with --log-opt mode=non-blocking
student_exec \
  --step-name "Run log-nonblock-app with mode=non-blocking" \
  --cmd "docker run -d --name log-nonblock-app --log-driver=json-file --log-opt mode=non-blocking alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig.Config mode
student_exec \
  --step-name "Verify mode=non-blocking on log-nonblock-app" \
  --cmd "docker inspect --format '{{index .HostConfig.LogConfig.Config \"mode\"}}' log-nonblock-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "non-blocking"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Non-blocking log delivery configured on 'log-nonblock-app'."

