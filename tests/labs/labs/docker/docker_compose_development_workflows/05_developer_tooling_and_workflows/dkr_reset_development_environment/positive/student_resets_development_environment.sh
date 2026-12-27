#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Resets Development Environment
# Module: docker-compose-development-workflows
# Section: 05-developer-tooling-and-workflows
# Lab ID: dkr-reset-development-environment
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reset-development-environment"

# Step 1: Perform full reset with docker compose down -v --remove-orphans
student_exec \
  --step-name "Reset \$HOME/cdw-labs/reset-env with down -v --remove-orphans" \
  --cmd "cd \"\$HOME/cdw-labs/reset-env\" && docker compose down -v --remove-orphans" \
  --expect-exit-code 0

# Step 2: Bring stack back up cleanly and verify FRESH_INIT exists
student_exec \
  --step-name "Bring reset-env back up and verify /data/FRESH_INIT" \
  --cmd "cd \"\$HOME/cdw-labs/reset-env\" && docker compose up -d && docker compose exec -T app cat /data/FRESH_INIT" \
  --expect-exit-code 0 \
  --expect-stdout-contains "fresh"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Development environment was cleanly reset and re-initialized."

