#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Automates Resource Inspection with CLI
# Module: docker-cli-and-command-operations
# Section: 06-docker-cli-productivity-and-automation
# Lab ID: dkr-automate-resource-inspection-with-cli
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-automate-resource-inspection-with-cli"

# Step 1: Check running cli-auto- containers
student_exec \
  --step-name "List running cli-auto- container IDs" \
  --cmd "docker ps -q --filter name=cli-auto-" \
  --expect-exit-code 0

# Step 2: Loop over container IDs and save sorted <name>:<status>
student_exec \
  --step-name "Inspect cli-auto- containers in a loop and save to auto_health.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && { for cid in \$(docker ps -q --filter name=cli-auto-); do docker inspect \"\$cid\" --format '{{.Name}}:{{.State.Status}}' | sed 's|^/||'; done; } | sort > \"\$HOME/docker-cli/auto_health.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify auto_health.txt
student_exec \
  --step-name "Verify auto_health.txt contents" \
  --cmd "cat \"\$HOME/docker-cli/auto_health.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-auto-a:running"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Automated CLI resource inspection verified."

