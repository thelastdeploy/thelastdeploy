#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restores Container Log Access
# Module: docker-logging-drivers
# Section: 07-logging-driver-troubleshooting
# Lab ID: dkr-restore-container-log-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restore-container-log-access"

# Step 1: Recreate log-restore-app using --log-driver=local
student_exec \
  --step-name "Recreate log-restore-app with --log-driver=local" \
  --cmd "docker rm -f log-restore-app && docker run -d --name log-restore-app --log-driver=local alpine:3.18.5 sh -c 'echo restored-access-ok; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify docker logs returns restored-access-ok
student_exec \
  --step-name "Verify docker logs log-restore-app" \
  --cmd "sleep 1 && docker logs log-restore-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "restored-access-ok"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container log access restored with local driver."

