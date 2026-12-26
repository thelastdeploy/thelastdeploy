#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Forwards Container Logs to Fluentd
# Module: docker-logging-drivers
# Section: 05-remote-logging-drivers
# Lab ID: dkr-forward-container-logs-to-fluentd
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-forward-container-logs-to-fluentd"

# Step 1: Start log-fluentd-app with --log-driver=fluentd
student_exec \
  --step-name "Run log-fluentd-app with fluentd driver" \
  --cmd "docker run -d --name log-fluentd-app --log-driver=fluentd --log-opt fluentd-address=127.0.0.1:24224 --log-opt fluentd-async=true alpine:3.18.5 sh -c 'echo fluentd-test-msg; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig
student_exec \
  --step-name "Verify LogConfig on log-fluentd-app" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig}}' log-fluentd-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "fluentd"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container configured to forward logs to local Fluentd endpoint."

