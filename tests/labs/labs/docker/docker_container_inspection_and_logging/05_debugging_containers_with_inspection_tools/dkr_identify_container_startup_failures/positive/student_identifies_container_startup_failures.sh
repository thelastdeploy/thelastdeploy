#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Container Startup Failures
# Module: docker-container-inspection-and-logging
# Section: 05-debugging-containers-with-inspection-tools
# Lab ID: dkr-identify-container-startup-failures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-container-startup-failures"

# Step 1: Inspect State.Status, State.ExitCode, and State.Error
student_exec \
  --step-name "Inspect startup failure state and error for insp-fail-start" \
  --cmd "docker inspect insp-fail-start --format 'status={{.State.Status}} exit={{.State.ExitCode}} error={{.State.Error}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=created"

# Step 2: Record startup failure findings to startup_fail.txt
student_exec \
  --step-name "Write startup failure details to \$HOME/insp-labs/startup_fail.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && printf 'failed=yes\nexit_code=%s\n' \"\$(docker inspect insp-fail-start --format '{{.State.ExitCode}}')\" > \"\$HOME/insp-labs/startup_fail.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify file contents
student_exec \
  --step-name "Verify startup_fail.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/startup_fail.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "failed=yes"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container startup failure identified."

