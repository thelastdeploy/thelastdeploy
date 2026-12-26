#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Production Compose Override
# Module: docker-compose-production-deployment
# Section: 02-production-configuration-and-overrides
# Lab ID: dkr-create-production-compose-override
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-production-compose-override"

# Step 1: Create compose.prod.yaml with restart policy and APP_ENV=production
student_exec \
  --step-name "Create compose.prod.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/prod-override/compose.prod.yaml
services:
  api:
    restart: unless-stopped
    environment:
      APP_ENV: production
EOF" \
  --expect-exit-code 0

# Step 2: Start stack explicitly with compose.yaml and compose.prod.yaml
student_exec \
  --step-name "Start production Compose stack" \
  --cmd "cd \$HOME/cpd-labs/prod-override && docker compose -f compose.yaml -f compose.prod.yaml up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production override compose.prod.yaml applied."
