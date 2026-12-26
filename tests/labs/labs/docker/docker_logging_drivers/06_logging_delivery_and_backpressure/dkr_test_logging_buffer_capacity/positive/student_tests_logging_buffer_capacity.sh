#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Logging Buffer Capacity
# Module: docker-logging-drivers
# Section: 06-logging-delivery-and-backpressure
# Lab ID: dkr-test-logging-buffer-capacity
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-logging-buffer-capacity"

# Step 1: Start log-buf-app with mode=non-blocking and max-buffer-size=4m
student_exec \
  --step-name "Run log-buf-app with max-buffer-size=4m" \
  --cmd "docker run -d --name log-buf-app --log-driver=json-file --log-opt mode=non-blocking --log-opt max-buffer-size=4m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig.Config
student_exec \
  --step-name "Verify max-buffer-size=4m on log-buf-app" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-buf-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "4m"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Non-blocking ring buffer capacity configured to 4m."

