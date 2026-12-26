#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Runtime State Transitions
# Module: docker-runtime-internals
# Section: 02-container-creation-and-runtime-lifecycle
# Lab ID: dkr-inspect-container-runtime-state-transitions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-runtime-state-transitions"

# Step 1: Pause, unpause, and stop rti-transitions while recording State.Status
student_exec \
  --step-name "Transition rti-transitions through pause, unpause, and stop" \
  --cmd "docker pause rti-transitions
docker inspect --format '{{.State.Status}}' rti-transitions > \$HOME/rti-labs/transitions/transitions.txt
docker unpause rti-transitions
docker inspect --format '{{.State.Status}}' rti-transitions >> \$HOME/rti-labs/transitions/transitions.txt
docker stop -t 1 rti-transitions
docker inspect --format '{{.State.Status}}' rti-transitions >> \$HOME/rti-labs/transitions/transitions.txt" \
  --expect-exit-code 0

# Step 2: Verify transitions.txt contents
student_exec \
  --step-name "Verify transitions.txt contents" \
  --cmd "cat \$HOME/rti-labs/transitions/transitions.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exited"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime state transitions recorded."
