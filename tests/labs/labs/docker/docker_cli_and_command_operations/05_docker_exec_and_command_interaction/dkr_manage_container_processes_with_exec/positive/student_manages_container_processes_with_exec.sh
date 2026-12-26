#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Manages Container Processes with Exec
# Module: docker-cli-and-command-operations
# Section: 05-docker-exec-and-command-interaction
# Lab ID: dkr-manage-container-processes-with-exec
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-manage-container-processes-with-exec"

# Step 1: Inspect processes inside cli-proc-box
student_exec \
  --step-name "List processes inside cli-proc-box" \
  --cmd "docker exec cli-proc-box ps -ef" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep 500"

# Step 2: Terminate only sleep 500 and record PID 1 command
student_exec \
  --step-name "Kill sleep 500 inside cli-proc-box" \
  --cmd "docker exec cli-proc-box pkill -f 'sleep 500'" \
  --expect-exit-code 0

student_exec \
  --step-name "Record PID 1 command to pid1.txt" \
  --cmd 'mkdir -p "$HOME/docker-cli" && docker exec cli-proc-box sh -c "tr \"\0\" \" \" < /proc/1/cmdline; echo" > "$HOME/docker-cli/pid1.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify sleep 500 is gone and pid1.txt contains sleep 1000
student_exec \
  --step-name "Verify sleep 500 is terminated and pid1.txt is populated" \
  --cmd "docker exec cli-proc-box ps -ef && cat \"\$HOME/docker-cli/pid1.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep 1000"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container processes inspected and managed via docker exec."

