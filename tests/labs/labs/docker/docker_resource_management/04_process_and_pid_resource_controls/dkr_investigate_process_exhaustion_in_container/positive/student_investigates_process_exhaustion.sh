#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Process Exhaustion in Container
# Module: docker-resource-management
# Section: 04-process-and-pid-resource-controls
# Lab ID: dkr-investigate-process-exhaustion-in-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-process-exhaustion-in-container"

# Step 1: Run bounded fork test with --pids-limit=8 and capture fork error
student_exec \
  --step-name "Run bounded fork test and capture fork-error.log" \
  --cmd "docker run --rm --pids-limit=8 alpine:3.18.5 sh -c 'for i in \$(seq 1 12); do sleep 2 & done; wait' > \$HOME/res-labs/pid-exhaust/fork-error.log 2>&1 || true" \
  --expect-exit-code 0

# Step 2: Verify fork-error.log captured the fork limit error
student_exec \
  --step-name "Verify fork-error.log contents" \
  --cmd "cat \$HOME/res-labs/pid-exhaust/fork-error.log" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bounded process exhaustion observed and contained by --pids-limit."

