#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Engine Runtime Responsibilities
# Module: docker-runtime-internals
# Section: 03-docker-engine-api-and-runtime-interaction
# Lab ID: dkr-investigate-engine-runtime-responsibilities
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-engine-runtime-responsibilities"

# Step 1: Inspect DefaultRuntime and Driver via docker info
student_exec \
  --step-name "Save DefaultRuntime and Driver to engine-runtime.txt" \
  --cmd "docker info --format 'runtime={{.DefaultRuntime}} driver={{.Driver}}' > \$HOME/rti-labs/resp/engine-runtime.txt" \
  --expect-exit-code 0

# Step 2: Verify engine-runtime.txt contents
student_exec \
  --step-name "Verify engine-runtime.txt contents" \
  --cmd "cat \$HOME/rti-labs/resp/engine-runtime.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "runtime="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Engine runtime and storage driver inspected."
