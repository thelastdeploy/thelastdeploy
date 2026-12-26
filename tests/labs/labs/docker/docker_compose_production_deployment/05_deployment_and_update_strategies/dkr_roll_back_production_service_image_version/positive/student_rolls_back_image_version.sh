#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Rolls Back Production Service Image Version
# Module: docker-compose-production-deployment
# Section: 05-deployment-and-update-strategies
# Lab ID: dkr-roll-back-production-service-image-version
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-roll-back-production-service-image-version"

# Step 1: Update .env to pin APP_VERSION=1.0.0 and redeploy with --no-build
student_exec \
  --step-name "Roll back APP_VERSION=1.0.0 and redeploy" \
  --cmd "echo 'APP_VERSION=1.0.0' > \$HOME/cpd-labs/rollback-ver/.env && cd \$HOME/cpd-labs/rollback-ver && docker compose up -d --no-build" \
  --expect-exit-code 0

# Step 2: Verify http://localhost:8106/ returns healthy-v1.0.0
student_exec \
  --step-name "Verify http://localhost:8106/ returns healthy-v1.0.0" \
  --cmd "sleep 2 && curl -fsS http://localhost:8106/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "healthy-v1.0.0"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production service rolled back to cpd-app:1.0.0."

