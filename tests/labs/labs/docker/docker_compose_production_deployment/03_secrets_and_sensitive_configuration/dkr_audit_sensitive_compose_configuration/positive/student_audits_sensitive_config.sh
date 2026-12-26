#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits Sensitive Compose Configuration
# Module: docker-compose-production-deployment
# Section: 03-secrets-and-sensitive-configuration
# Lab ID: dkr-audit-sensitive-compose-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-sensitive-compose-configuration"

# Step 1: Write secret file and migrate DB_PASSWORD from environment to secrets
student_exec \
  --step-name "Move DB_PASSWORD to file-based secret" \
  --cmd "echo 'super-insecure-plaintext-pass' > \$HOME/cpd-labs/audit-secrets/secrets/db_password.txt
cat <<'EOF' > \$HOME/cpd-labs/audit-secrets/compose.yaml
services:
  app:
    image: alpine:3.18.5
    environment:
      APP_ENV: production
    secrets:
      - db_password
    command: [\"sh\", \"-c\", \"sleep infinity\"]

secrets:
  db_password:
    file: ./secrets/db_password.txt
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and verify secret mount
student_exec \
  --step-name "Start stack and verify /run/secrets/db_password" \
  --cmd "cd \$HOME/cpd-labs/audit-secrets && docker compose up -d && docker compose exec -T app cat /run/secrets/db_password" \
  --expect-exit-code 0 \
  --expect-stdout-contains "super-insecure-plaintext-pass"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Plaintext DB_PASSWORD removed from environment and migrated to Compose secrets."
