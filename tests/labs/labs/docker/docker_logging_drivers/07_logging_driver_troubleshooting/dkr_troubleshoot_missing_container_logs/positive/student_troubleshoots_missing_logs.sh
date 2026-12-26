#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Troubleshoots Missing Container Logs
# Module: docker-logging-drivers
# Section: 07-logging-driver-troubleshooting
# Lab ID: dkr-troubleshoot-missing-container-logs
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-troubleshoot-missing-container-logs"

# Step 1: Inspect log-missing-app command
student_exec \
  --step-name "Inspect log-missing-app Config.Cmd" \
  --cmd "docker inspect --format '{{.Config.Cmd}}' log-missing-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/var/log/app.log"

# Step 2: Recreate log-missing-app writing to stdout and verify docker logs
student_exec \
  --step-name "Recreate log-missing-app writing to stdout" \
  --cmd "docker rm -f log-missing-app && docker run -d --name log-missing-app alpine:3.18.5 sh -c 'echo app-log-restored; sleep infinity' && sleep 1 && docker logs log-missing-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-log-restored"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container logs restored to stdout and visible via docker logs."

