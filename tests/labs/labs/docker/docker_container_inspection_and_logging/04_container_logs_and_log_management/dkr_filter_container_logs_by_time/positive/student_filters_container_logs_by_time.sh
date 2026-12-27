#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Filters Container Logs by Time
# Module: docker-container-inspection-and-logging
# Section: 04-container-logs-and-log-management
# Lab ID: dkr-filter-container-logs-by-time
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-filter-container-logs-by-time"

# Step 1: Inspect full logs with timestamps
student_exec \
  --step-name "Inspect insp-time-app logs with timestamps" \
  --cmd "docker logs -t insp-time-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "recent-event"

# Step 2: Capture only the most recent event into recent.log
student_exec \
  --step-name "Capture recent-event with --tail 1 into recent.log" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker logs --tail 1 insp-time-app > \"\$HOME/insp-labs/recent.log\"" \
  --expect-exit-code 0

# Step 3: Self-verify recent.log
student_exec \
  --step-name "Verify recent.log contents" \
  --cmd "cat \"\$HOME/insp-labs/recent.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "recent-event"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Filtered container logs to recent output."

