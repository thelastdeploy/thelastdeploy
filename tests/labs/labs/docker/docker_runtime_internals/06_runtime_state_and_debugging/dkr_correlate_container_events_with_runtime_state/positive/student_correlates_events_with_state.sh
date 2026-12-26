#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Correlates Container Events with Runtime State
# Module: docker-runtime-internals
# Section: 06-runtime-state-and-debugging
# Lab ID: dkr-correlate-container-events-with-runtime-state
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-correlate-container-events-with-runtime-state"

# Step 1: Stop rti-corr-ctr and correlate die event with State.ExitCode
student_exec \
  --step-name "Stop rti-corr-ctr and correlate die event with ExitCode" \
  --cmd "docker stop -t 1 rti-corr-ctr
sleep 1
EV=\$(docker events --since 2m --until \"\$(date -u +%Y-%m-%dT%H:%M:%SZ)\" --filter container=rti-corr-ctr --filter event=die --format '{{.Action}}' | head -n1)
EX=\$(docker inspect --format '{{.State.ExitCode}}' rti-corr-ctr)
printf 'event=%s\nexit=%s\n' \"\$EV\" \"\$EX\" > \$HOME/rti-labs/corr-ev/correlated.txt" \
  --expect-exit-code 0

# Step 2: Verify correlated.txt contents
student_exec \
  --step-name "Verify correlated.txt contents" \
  --cmd "cat \$HOME/rti-labs/corr-ev/correlated.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "event=die"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Engine die event correlated with container ExitCode."
