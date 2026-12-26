#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures JSON-File Logging
# Module: docker-logging-drivers
# Section: 02-built-in-logging-drivers
# Lab ID: dkr-configure-json-file-logging
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-json-file-logging"

# Step 1: Start log-json-app with --log-driver=json-file
student_exec \
  --step-name "Run log-json-app with --log-driver=json-file" \
  --cmd "docker run -d --name log-json-app --log-driver=json-file alpine:3.18.5 sh -c 'echo json-log-line; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify docker logs output
student_exec \
  --step-name "Verify docker logs log-json-app" \
  --cmd "sleep 1 && docker logs log-json-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "json-log-line"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'log-json-app' configured with json-file logging driver."

