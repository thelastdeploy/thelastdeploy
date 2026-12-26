#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Exit State
# Module: docker-container-inspection-and-logging
# Section: 05-debugging-containers-with-inspection-tools
# Lab ID: dkr-investigate-container-exit-state
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-exit-state"

# Step 1: Inspect container exit state and OOMKilled flag
student_exec \
  --step-name "Inspect State.Status, ExitCode, and OOMKilled for insp-exit-app" \
  --cmd "docker inspect insp-exit-app --format 'status={{.State.Status}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exit=42"

# Step 2: Write observed state values to exit_state.txt
student_exec \
  --step-name "Record exit state details in \$HOME/insp-labs/exit_state.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker inspect insp-exit-app --format 'status={{.State.Status}}
exit_code={{.State.ExitCode}}
oom_killed={{.State.OOMKilled}}' > \"\$HOME/insp-labs/exit_state.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify file contents
student_exec \
  --step-name "Verify exit_state.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/exit_state.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "oom_killed=false"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container exit state and OOM status verified."

