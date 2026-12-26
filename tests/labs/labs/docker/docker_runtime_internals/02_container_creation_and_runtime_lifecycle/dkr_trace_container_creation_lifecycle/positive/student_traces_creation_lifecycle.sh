#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Traces Container Creation Lifecycle
# Module: docker-runtime-internals
# Section: 02-container-creation-and-runtime-lifecycle
# Lab ID: dkr-trace-container-creation-lifecycle
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-trace-container-creation-lifecycle"

# Step 1: Create rti-lifecycle without starting it and record created state
student_exec \
  --step-name "Create rti-lifecycle and record created state" \
  --cmd "docker create --name rti-lifecycle alpine:3.18.5 sleep infinity
docker inspect --format 'created_status={{.State.Status}} created_pid={{.State.Pid}}' rti-lifecycle > \$HOME/rti-labs/lifecycle/states.txt" \
  --expect-exit-code 0

# Step 2: Start rti-lifecycle and append started_status
student_exec \
  --step-name "Start rti-lifecycle and record running state" \
  --cmd "docker start rti-lifecycle
docker inspect --format 'started_status={{.State.Status}}' rti-lifecycle >> \$HOME/rti-labs/lifecycle/states.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container creation and startup lifecycle traced."
