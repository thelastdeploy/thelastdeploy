#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Startup Failures
# Module: docker-runtime-internals
# Section: 02-container-creation-and-runtime-lifecycle
# Lab ID: dkr-investigate-container-startup-failures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-startup-failures"

# Step 1: Inspect State.ExitCode and State.Error on rti-fail-exec
student_exec \
  --step-name "Save State.ExitCode and State.Error to error.txt" \
  --cmd "docker inspect --format 'exit={{.State.ExitCode}} err={{.State.Error}}' rti-fail-exec > \$HOME/rti-labs/startup-fail/error.txt" \
  --expect-exit-code 0

# Step 2: Verify error.txt contents
student_exec \
  --step-name "Verify error.txt contents" \
  --cmd "cat \$HOME/rti-labs/startup-fail/error.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exit="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container startup failure exit code and OCI error recorded."
