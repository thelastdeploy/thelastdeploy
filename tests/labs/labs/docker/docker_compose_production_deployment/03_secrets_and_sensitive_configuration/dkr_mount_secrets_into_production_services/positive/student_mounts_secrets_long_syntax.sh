#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Secrets into Production Services
# Module: docker-compose-production-deployment
# Section: 03-secrets-and-sensitive-configuration
# Lab ID: dkr-mount-secrets-into-production-services
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-secrets-into-production-services"

# Step 1: Configure long-syntax secret mount with custom target and mode 0400
student_exec \
  --step-name "Configure long-syntax secret mount in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/mount-secrets/compose.yaml
services:
  backend:
    image: alpine:3.18.5
    secrets:
      - source: db_pass
        target: /run/secrets/custom_db_pass
        mode: 0400
    command: [\"sh\", \"-c\", \"sleep infinity\"]

secrets:
  db_pass:
    file: ./secrets/db_pass.txt
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and verify secret content and long-syntax config
student_exec \
  --step-name "Start stack and verify /run/secrets/custom_db_pass" \
  --cmd "cd \$HOME/cpd-labs/mount-secrets && docker compose up -d && docker compose exec -T backend cat /run/secrets/custom_db_pass" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dummy-db-pass-456"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Secret mounted at custom target with mode 0400."
