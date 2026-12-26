#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pulls and Recreates Updated Production Services
# Module: docker-compose-production-deployment
# Section: 05-deployment-and-update-strategies
# Lab ID: dkr-pull-and-recreate-updated-production-services
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pull-and-recreate-updated-production-services"

# Step 1: Pull updated web image and recreate container
student_exec \
  --step-name "Pull updated prod-svc:1.0 and recreate web" \
  --cmd "cd \$HOME/cpd-labs/pull-recreate && docker compose pull web && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Verify http://localhost:8105/ returns release-v2
student_exec \
  --step-name "Verify http://localhost:8105/ returns release-v2" \
  --cmd "sleep 2 && curl -fsS http://localhost:8105/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "release-v2"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Updated production image pulled and service recreated."

