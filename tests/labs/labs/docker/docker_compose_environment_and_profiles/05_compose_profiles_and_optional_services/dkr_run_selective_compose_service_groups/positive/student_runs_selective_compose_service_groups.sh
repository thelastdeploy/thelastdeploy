#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Selective Compose Service Groups
# Module: docker-compose-environment-and-profiles
# Section: 05-compose-profiles-and-optional-services
# Lab ID: dkr-run-selective-compose-service-groups
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-selective-compose-service-groups"

# Step 1: Start ce-sel-prof with --profile admin only
student_exec \
  --step-name "Start ce-sel-prof with --profile admin" \
  --cmd "cd \"\$HOME/ce-labs/sel-prof\" && docker compose --profile admin up -d" \
  --expect-exit-code 0

# Step 2: Verify core and admin-ui are running
student_exec \
  --step-name "Verify core and admin-ui are running" \
  --cmd "cd \"\$HOME/ce-labs/sel-prof\" && docker compose --profile admin ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "admin-ui"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Selective service group started with --profile admin."

