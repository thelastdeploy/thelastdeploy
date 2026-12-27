#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Examines Container Entrypoint Execution
# Module: docker-runtime-internals
# Section: 05-runtime-configuration-and-hooks
# Lab ID: dkr-examine-container-entrypoint-execution
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-examine-container-entrypoint-execution"

# Step 1: Inspect PID 1 command names on rti-exec-form and rti-shell-form
student_exec \
  --step-name "Record PID 1 comm for exec_form and shell_form" \
  --cmd "EXEC_COMM=\$(docker exec rti-exec-form cat /proc/1/comm | tr -d ' \r\n')
SHELL_COMM=\$(docker exec rti-shell-form cat /proc/1/comm | tr -d ' \r\n')
printf 'exec_form=%s\nshell_form=%s\n' \"\$EXEC_COMM\" \"\$SHELL_COMM\" > \$HOME/rti-labs/ep-exec/pid1-comms.txt" \
  --expect-exit-code 0

# Step 2: Verify pid1-comms.txt contents
student_exec \
  --step-name "Verify pid1-comms.txt contents" \
  --cmd "cat \$HOME/rti-labs/ep-exec/pid1-comms.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exec_form=sleep"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Exec-form vs. shell-form PID 1 execution verified."
