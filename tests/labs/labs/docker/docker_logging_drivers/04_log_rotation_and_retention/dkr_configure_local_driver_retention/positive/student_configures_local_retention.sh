#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Local Driver Retention
# Module: docker-logging-drivers
# Section: 04-log-rotation-and-retention
# Lab ID: dkr-configure-local-driver-retention
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-local-driver-retention"

# Step 1: Start log-rot-local with local driver retention options
student_exec \
  --step-name "Run log-rot-local with max-size=2m, max-file=4, compress=true" \
  --cmd "docker run -d --name log-rot-local --log-driver=local --log-opt max-size=2m --log-opt max-file=4 --log-opt compress=true alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig
student_exec \
  --step-name "Verify LogConfig on log-rot-local" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig}}' log-rot-local" \
  --expect-exit-code 0 \
  --expect-stdout-contains "compress"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: local logging driver retention options configured."

