#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Process Consumption
# Module: docker-resource-management
# Section: 04-process-and-pid-resource-controls
# Lab ID: dkr-inspect-container-process-consumption
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-process-consumption"

# Step 1: Inspect active PIDs in res-proc-watch and save to pids.txt
student_exec \
  --step-name "Save res-proc-watch PIDs count to pids.txt" \
  --cmd "docker stats --no-stream --format '{{.PIDs}}' res-proc-watch > \$HOME/res-labs/pid-watch/pids.txt" \
  --expect-exit-code 0

# Step 2: Verify pids.txt contents
student_exec \
  --step-name "Verify pids.txt contains numeric PID count" \
  --cmd "cat \$HOME/res-labs/pid-watch/pids.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container PID consumption inspected"

