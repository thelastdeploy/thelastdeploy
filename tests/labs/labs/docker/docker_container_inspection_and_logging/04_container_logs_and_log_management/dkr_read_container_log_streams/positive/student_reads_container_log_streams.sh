#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reads Container Log Streams
# Module: docker-container-inspection-and-logging
# Section: 04-container-logs-and-log-management
# Lab ID: dkr-read-container-log-streams
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-read-container-log-streams"

# Step 1: Inspect combined logs
student_exec \
  --step-name "Check docker logs output for insp-streams-app" \
  --cmd "docker logs insp-streams-app 2>&1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "stdout-line"

# Step 2: Redirect stdout and stderr into separate files
student_exec \
  --step-name "Separate stdout and stderr into stdout.log and stderr.log" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker logs insp-streams-app > \"\$HOME/insp-labs/stdout.log\" 2> \"\$HOME/insp-labs/stderr.log\"" \
  --expect-exit-code 0

# Step 3: Self-verify both log files
student_exec \
  --step-name "Verify stdout.log and stderr.log" \
  --cmd "cat \"\$HOME/insp-labs/stdout.log\" \"\$HOME/insp-labs/stderr.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "stderr-line"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container stdout and stderr streams separated accurately."

