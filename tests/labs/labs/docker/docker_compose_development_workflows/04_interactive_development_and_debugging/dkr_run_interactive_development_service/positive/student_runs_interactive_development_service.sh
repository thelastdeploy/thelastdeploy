#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Interactive Development Service
# Module: docker-compose-development-workflows
# Section: 04-interactive-development-and-debugging
# Lab ID: dkr-run-interactive-development-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-interactive-development-service"

# Step 1: Run one-off toolbox container with --rm to read VERSION and write task-output.txt
student_exec \
  --step-name "Run one-off toolbox container with --rm to write task-output.txt" \
  --cmd "cd \"\$HOME/cdw-labs/interactive-run\" && docker compose run --rm toolbox sh -c 'echo \"verified-version=\$(cat /workspace/VERSION)\" > /workspace/task-output.txt'" \
  --expect-exit-code 0

# Step 2: Verify no leftover containers remain and task-output.txt is accurate
student_exec \
  --step-name "Verify task-output.txt and no leftover containers" \
  --cmd "cd \"\$HOME/cdw-labs/interactive-run\" && cat workspace/task-output.txt && test -z \"\$(docker compose ps -a --format '{{.Name}}')\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "verified-version=2.4.1"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: One-off interactive task executed cleanly with --rm"

