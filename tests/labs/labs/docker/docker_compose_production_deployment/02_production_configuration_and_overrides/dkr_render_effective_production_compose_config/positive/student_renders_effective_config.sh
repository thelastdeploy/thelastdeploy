#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Renders Effective Production Compose Config
# Module: docker-compose-production-deployment
# Section: 02-production-configuration-and-overrides
# Lab ID: dkr-render-effective-production-compose-config
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-render-effective-production-compose-config"

# Step 1: Render merged production config using .env.prod into effective-prod.yaml
student_exec \
  --step-name "Render effective production Compose config" \
  --cmd "cd \$HOME/cpd-labs/render-prod && docker compose --env-file .env.prod -f compose.yaml -f compose.prod.yaml config > effective-prod.yaml" \
  --expect-exit-code 0

# Step 2: Verify effective-prod.yaml includes APP_ENV: production
student_exec \
  --step-name "Verify effective-prod.yaml contents" \
  --cmd "cat \$HOME/cpd-labs/render-prod/effective-prod.yaml" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP_ENV: production"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Effective production Compose configuration rendered."
