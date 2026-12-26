#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose File-Based Secrets
# Module: docker-compose-environment-and-profiles
# Section: 06-configuration-safety-and-secret-handling
# Lab ID: dkr-configure-compose-file-based-secrets
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-file-based-secrets"

# Step 1: Create compose.yaml mounting db_password secret from ./db_password.txt
student_exec \
  --step-name "Create \$HOME/ce-labs/file-secret/compose.yaml with file-based secret" \
  --cmd "cat <<'EOF' > \"\$HOME/ce-labs/file-secret/compose.yaml\"
name: ce-file-secret

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    secrets:
      - db_password

secrets:
  db_password:
    file: ./db_password.txt
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start ce-file-secret project" \
  --cmd "cd \"\$HOME/ce-labs/file-secret\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify /run/secrets/db_password inside app container
student_exec \
  --step-name "Verify /run/secrets/db_password inside app container" \
  --cmd "cd \"\$HOME/ce-labs/file-secret\" && docker compose exec -T app cat /run/secrets/db_password" \
  --expect-exit-code 0 \
  --expect-stdout-contains "s3cr3t-file-pw"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose file-based secret mounted at /run/secrets/db_password."

