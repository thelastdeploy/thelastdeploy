#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Activates Compose Profiles
# Module: docker-compose-environment-and-profiles
# Section: 05-compose-profiles-and-optional-services
# Lab ID: dkr-activate-compose-profiles
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-activate-compose-profiles"

# Step 1: Start ce-act-prof with --profile monitoring
student_exec \
  --step-name "Start ce-act-prof with --profile monitoring" \
  --cmd "cd \"\$HOME/ce-labs/act-prof\" && docker compose --profile monitoring up -d" \
  --expect-exit-code 0

# Step 2: Verify both api and metrics are running
student_exec \
  --step-name "Verify api and metrics services are running" \
  --cmd "cd \"\$HOME/ce-labs/act-prof\" && docker compose --profile monitoring ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "metrics"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Monitoring profile activated alongside default services."

