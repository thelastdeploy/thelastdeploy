#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Production Secrets
# Module: docker-compose-production-deployment
# Section: 03-secrets-and-sensitive-configuration
# Lab ID: dkr-configure-compose-production-secrets
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-production-secrets"

# Step 1: Configure top-level api_key secret and attach to api service
student_exec \
  --step-name "Configure api_key secret in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/prod-secrets/compose.yaml
services:
  api:
    image: alpine:3.18.5
    secrets:
      - api_key
    command: [\"sh\", \"-c\", \"sleep infinity\"]

secrets:
  api_key:
    file: ./secrets/api_key.txt
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and verify secret mount
student_exec \
  --step-name "Start stack and inspect /run/secrets/api_key" \
  --cmd "cd \$HOME/cpd-labs/prod-secrets && docker compose up -d && docker compose exec -T api cat /run/secrets/api_key" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dummy-prod-key-789"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose production secret configured and mounted at /run/secrets/api_key."
