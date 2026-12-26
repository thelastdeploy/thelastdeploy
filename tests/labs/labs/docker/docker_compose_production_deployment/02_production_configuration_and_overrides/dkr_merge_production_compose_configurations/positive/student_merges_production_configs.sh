#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Merges Production Compose Configurations
# Module: docker-compose-production-deployment
# Section: 02-production-configuration-and-overrides
# Lab ID: dkr-merge-production-compose-configurations
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-merge-production-compose-configurations"

# Step 1: Start worker merging compose.yaml, compose.prod.yaml, and compose.limits.yaml
student_exec \
  --step-name "Start merged production Compose stack" \
  --cmd "cd \$HOME/cpd-labs/merge-prod && docker compose -f compose.yaml -f compose.prod.yaml -f compose.limits.yaml up -d" \
  --expect-exit-code 0

# Step 2: Verify worker is running with LOG_LEVEL=warn
student_exec \
  --step-name "Verify worker LOG_LEVEL=warn" \
  --cmd "cd \$HOME/cpd-labs/merge-prod && docker compose -f compose.yaml -f compose.prod.yaml -f compose.limits.yaml exec -T worker printenv LOG_LEVEL" \
  --expect-exit-code 0 \
  --expect-stdout-contains "warn"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Merged base, production, and limit Compose configurations."
