#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Analyzes Container Exit and Restart Behavior
# Module: docker-runtime-internals
# Section: 04-container-process-and-execution-model
# Lab ID: dkr-analyze-container-exit-and-restart-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-analyze-container-exit-and-restart-behavior"

# Step 1: Inspect RestartCount and State.ExitCode on rti-restart-onfail
student_exec \
  --step-name "Save RestartCount and ExitCode to restart-info.txt" \
  --cmd "sleep 2 && docker inspect --format 'restarts={{.RestartCount}} exit={{.State.ExitCode}}' rti-restart-onfail > \$HOME/rti-labs/exit-restart/restart-info.txt" \
  --expect-exit-code 0

# Step 2: Verify restart-info.txt contents
student_exec \
  --step-name "Verify restart-info.txt contents" \
  --cmd "cat \$HOME/rti-labs/exit-restart/restart-info.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exit=42"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container restart count and exit code analyzed."
