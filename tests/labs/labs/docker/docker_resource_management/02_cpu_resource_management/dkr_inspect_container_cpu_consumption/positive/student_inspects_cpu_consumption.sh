#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container CPU Consumption
# Module: docker-resource-management
# Section: 02-cpu-resource-management
# Lab ID: dkr-inspect-container-cpu-consumption
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-cpu-consumption"

# Step 1: Capture docker stats --no-stream snapshot for res-cpu-watch
student_exec \
  --step-name "Capture docker stats snapshot to cpu-usage.txt" \
  --cmd "docker stats --no-stream res-cpu-watch > \$HOME/res-labs/cpu-stats/cpu-usage.txt" \
  --expect-exit-code 0

# Step 2: Verify cpu-usage.txt contents
student_exec \
  --step-name "Verify cpu-usage.txt contents" \
  --cmd "cat \$HOME/res-labs/cpu-stats/cpu-usage.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "res-cpu-watch"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container CPU consumption snapshot captured."

