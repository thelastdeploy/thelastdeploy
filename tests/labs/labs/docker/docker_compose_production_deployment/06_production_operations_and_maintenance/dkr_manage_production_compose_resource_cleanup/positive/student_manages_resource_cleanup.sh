#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Manages Production Compose Resource Cleanup
# Module: docker-compose-production-deployment
# Section: 06-production-operations-and-maintenance
# Lab ID: dkr-manage-production-compose-resource-cleanup
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-manage-production-compose-resource-cleanup"

# Step 1: Remove orphaned legacy-worker container without deleting db_data
student_exec \
  --step-name "Clean up orphaned containers with --remove-orphans" \
  --cmd "cd \$HOME/cpd-labs/cleanup-prod && docker compose up -d --remove-orphans" \
  --expect-exit-code 0

# Step 2: Verify persistent volume data is intact
student_exec \
  --step-name "Verify persistent data in db container" \
  --cmd "cd \$HOME/cpd-labs/cleanup-prod && docker compose exec -T db cat /data/important.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "keep-me"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Orphaned container removed while preserving persistent volume data."

