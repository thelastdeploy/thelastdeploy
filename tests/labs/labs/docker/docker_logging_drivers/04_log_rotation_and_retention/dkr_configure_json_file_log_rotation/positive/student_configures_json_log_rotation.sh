#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures JSON-File Log Rotation
# Module: docker-logging-drivers
# Section: 04-log-rotation-and-retention
# Lab ID: dkr-configure-json-file-log-rotation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-json-file-log-rotation"

# Step 1: Start log-rot-json with json-file rotation options
student_exec \
  --step-name "Run log-rot-json with max-size=1m and max-file=3" \
  --cmd "docker run -d --name log-rot-json --log-driver=json-file --log-opt max-size=1m --log-opt max-file=3 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig
student_exec \
  --step-name "Verify LogConfig on log-rot-json" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig}}' log-rot-json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1m"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: json-file log rotation configured."

