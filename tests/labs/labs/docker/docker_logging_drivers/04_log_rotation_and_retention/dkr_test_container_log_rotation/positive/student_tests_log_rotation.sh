#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Container Log Rotation
# Module: docker-logging-drivers
# Section: 04-log-rotation-and-retention
# Lab ID: dkr-test-container-log-rotation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-container-log-rotation"

# Step 1: Start log-rot-test generating ~25 KB of logs with max-size=10k
student_exec \
  --step-name "Run log-rot-test to trigger json-file log rotation" \
  --cmd "docker run -d --name log-rot-test --log-driver=json-file --log-opt max-size=10k --log-opt max-file=2 alpine:3.18.5 sh -c 'for i in \$(seq 1 300); do printf \"%080d\n\" \"\$i\"; done; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify rotated .1 log file exists
student_exec \
  --step-name "Verify rotated log file .1 exists" \
  --cmd "sleep 2 && ls -la \"\$(docker inspect --format '{{.LogPath}}' log-rot-test).1\"" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container log rotation triggered and verified"

