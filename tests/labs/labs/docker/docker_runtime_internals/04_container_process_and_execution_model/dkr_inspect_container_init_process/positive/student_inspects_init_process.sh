#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Init Process
# Module: docker-runtime-internals
# Section: 04-container-process-and-execution-model
# Lab ID: dkr-inspect-container-init-process
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-init-process"

# Step 1: Inspect State.Pid on rti-pid1 and save to host-pid.txt
student_exec \
  --step-name "Save rti-pid1 State.Pid to host-pid.txt" \
  --cmd "docker inspect --format '{{.State.Pid}}' rti-pid1 > \$HOME/rti-labs/pid1/host-pid.txt" \
  --expect-exit-code 0

# Step 2: Verify host-pid.txt contains numeric PID
student_exec \
  --step-name "Verify host-pid.txt contents" \
  --cmd "cat \$HOME/rti-labs/pid1/host-pid.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container PID 1 correlated with host PID"
