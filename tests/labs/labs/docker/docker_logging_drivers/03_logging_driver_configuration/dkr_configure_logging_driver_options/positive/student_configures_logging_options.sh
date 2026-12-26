#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Logging Driver Options
# Module: docker-logging-drivers
# Section: 03-logging-driver-configuration
# Lab ID: dkr-configure-logging-driver-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-logging-driver-options"

# Step 1: Start log-opts-app with --log-driver=json-file and multiple --log-opt flags
student_exec \
  --step-name "Run log-opts-app with max-size, max-file, and labels options" \
  --cmd "docker run -d --name log-opts-app --log-driver=json-file --log-opt max-size=5m --log-opt max-file=2 --log-opt labels=tier --label tier=backend alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect LogConfig.Config
student_exec \
  --step-name "Verify LogConfig.Config on log-opts-app" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-opts-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "5m"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Logging driver options configured and verified."

