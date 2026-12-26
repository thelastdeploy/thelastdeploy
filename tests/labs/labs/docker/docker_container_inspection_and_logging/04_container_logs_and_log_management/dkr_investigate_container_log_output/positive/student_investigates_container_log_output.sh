#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Log Output
# Module: docker-container-inspection-and-logging
# Section: 04-container-logs-and-log-management
# Lab ID: dkr-investigate-container-log-output
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-log-output"

# Step 1: Inspect logs with timestamps
student_exec \
  --step-name "Inspect insp-err-app logs with timestamps" \
  --cmd "docker logs --timestamps insp-err-app 2>&1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ERROR:"

# Step 2: Extract ERROR line into error_line.txt
student_exec \
  --step-name "Extract ERROR line to error_line.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker logs --timestamps insp-err-app 2>&1 | grep 'ERROR:' > \"\$HOME/insp-labs/error_line.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify error_line.txt
student_exec \
  --step-name "Verify error_line.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/error_line.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "connection refused to db:5432"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Error log line identified and saved."

