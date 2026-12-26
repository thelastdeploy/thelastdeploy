#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Executes Development Commands in Compose
# Module: docker-compose-development-workflows
# Section: 04-interactive-development-and-debugging
# Lab ID: dkr-execute-development-commands-in-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-execute-development-commands-in-compose"

# Step 1: Start app service in detached mode
student_exec \
  --step-name "Start \$HOME/cdw-labs/exec-dev in detached mode" \
  --cmd "cd \"\$HOME/cdw-labs/exec-dev\" && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Execute command inside running app container to write exec-report.txt
student_exec \
  --step-name "Run docker compose exec -T app to write /workspace/exec-report.txt" \
  --cmd "cd \"\$HOME/cdw-labs/exec-dev\" && docker compose exec -T app sh -c 'printf \"%s\n%s\n\" \"\$APP_ENV\" \"\$(hostname)\" > /workspace/exec-report.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify exec-report.txt
student_exec \
  --step-name "Verify exec-report.txt contents" \
  --cmd "cat \"\$HOME/cdw-labs/exec-dev/workspace/exec-report.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dev-app"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Executed development inspection inside running 'app' service."

