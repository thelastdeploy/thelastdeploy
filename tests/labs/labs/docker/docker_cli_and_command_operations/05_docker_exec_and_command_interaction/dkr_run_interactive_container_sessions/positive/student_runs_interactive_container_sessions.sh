#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Interactive Container Sessions
# Module: docker-cli-and-command-operations
# Section: 05-docker-exec-and-command-interaction
# Lab ID: dkr-run-interactive-container-sessions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-interactive-container-sessions"

# Step 1: Verify cli-interactive-box is running
student_exec \
  --step-name "Check cli-interactive-box is running" \
  --cmd "docker ps --filter name=cli-interactive-box" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-interactive-box"

# Step 2: Run shell commands inside cli-interactive-box (non-interactive stdin for test harness)
student_exec \
  --step-name "Create /opt/session_note.txt and /opt/whoami.txt inside container" \
  --cmd "docker exec cli-interactive-box sh -c 'echo \"interactive-ok\" > /opt/session_note.txt && whoami > /opt/whoami.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify both files inside container
student_exec \
  --step-name "Verify session files inside cli-interactive-box" \
  --cmd "docker exec cli-interactive-box sh -c 'cat /opt/session_note.txt /opt/whoami.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "interactive-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Interactive container session tasks verified."

