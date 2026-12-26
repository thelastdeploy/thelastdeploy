#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Local Logging Driver
# Module: docker-logging-drivers
# Section: 02-built-in-logging-drivers
# Lab ID: dkr-configure-local-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-local-logging-driver"

# Step 1: Start log-local-app with --log-driver=local
student_exec \
  --step-name "Run log-local-app with --log-driver=local" \
  --cmd "docker run -d --name log-local-app --log-driver=local alpine:3.18.5 sh -c 'echo local-driver-ok; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify docker logs output
student_exec \
  --step-name "Verify docker logs log-local-app" \
  --cmd "sleep 1 && docker logs log-local-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "local-driver-ok"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'log-local-app' running with local logging driver."

