#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Out-of-Memory Events
# Module: docker-resource-management
# Section: 03-memory-and-swap-management
# Lab ID: dkr-investigate-container-out-of-memory-events
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-out-of-memory-events"

# Step 1: Inspect OOMKilled and ExitCode on res-oom-sample
student_exec \
  --step-name "Inspect res-oom-sample OOM state and save oom-report.txt" \
  --cmd "docker inspect --format 'oom={{.State.OOMKilled}} exit={{.State.ExitCode}}' res-oom-sample > \$HOME/res-labs/oom/oom-report.txt" \
  --expect-exit-code 0

# Step 2: Verify oom-report.txt contents
student_exec \
  --step-name "Verify oom-report.txt contents" \
  --cmd "cat \$HOME/res-labs/oom/oom-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "oom="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container OOM event state inspected and recorded."

