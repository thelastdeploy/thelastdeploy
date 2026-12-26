#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Executes Commands in Running Containers
# Module: docker-cli-and-command-operations
# Section: 05-docker-exec-and-command-interaction
# Lab ID: dkr-execute-commands-in-running-containers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-execute-commands-in-running-containers"

# Step 1: Verify cli-exec-target is running
student_exec \
  --step-name "Check cli-exec-target container is running" \
  --cmd "docker ps --filter name=cli-exec-target" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-exec-target"

# Step 2: Create /tmp/status.txt inside cli-exec-target via sh -c
student_exec \
  --step-name "Write exec-verified to /tmp/status.txt inside container" \
  --cmd "docker exec cli-exec-target sh -c 'echo \"exec-verified\" > /tmp/status.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify /tmp/status.txt from host
student_exec \
  --step-name "Verify /tmp/status.txt inside cli-exec-target" \
  --cmd "docker exec cli-exec-target cat /tmp/status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exec-verified"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Command executed inside running container."

