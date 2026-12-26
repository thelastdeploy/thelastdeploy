#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Logging Delivery Failures
# Module: docker-logging-drivers
# Section: 06-logging-delivery-and-backpressure
# Lab ID: dkr-investigate-logging-delivery-failures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-logging-delivery-failures"

# Step 1: Inspect log-fail-demo LogConfig.Config
student_exec \
  --step-name "Inspect log-fail-demo LogConfig.Config" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-fail-demo" \
  --expect-exit-code 0 \
  --expect-stdout-contains "blocking"

# Step 2: Recreate log-fail-demo with mode=non-blocking and max-buffer-size=2m
student_exec \
  --step-name "Recreate log-fail-demo with non-blocking delivery" \
  --cmd "docker rm -f log-fail-demo && docker run -d --name log-fail-demo --log-driver=json-file --log-opt mode=non-blocking --log-opt max-buffer-size=2m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'log-fail-demo' updated to non-blocking delivery with 2m buffer."

