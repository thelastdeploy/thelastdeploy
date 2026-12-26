#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Prevents Sensitive Values in Compose Files
# Module: docker-compose-environment-and-profiles
# Section: 06-configuration-safety-and-secret-handling
# Lab ID: dkr-prevent-sensitive-values-in-compose-files
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-prevent-sensitive-values-in-compose-files"

# Step 1: Parameterize compose.yaml, externalize API_KEY to .env, and gitignore .env
student_exec \
  --step-name "Externalize API_KEY to .env and add .env to .gitignore" \
  --cmd "cat <<'EOF' > \"\$HOME/ce-labs/safe-cfg/compose.yaml\"
services:
  api:
    image: alpine:3.18.5
    environment:
      API_KEY: \"\${API_KEY}\"
EOF
echo 'API_KEY=externalized-key' > \"\$HOME/ce-labs/safe-cfg/.env\"
echo '.env' > \"\$HOME/ce-labs/safe-cfg/.gitignore\"" \
  --expect-exit-code 0

# Step 2: Verify resolved config interpolates API_KEY from .env
student_exec \
  --step-name "Verify API_KEY interpolation via docker compose config" \
  --cmd "cd \"\$HOME/ce-labs/safe-cfg\" && docker compose config" \
  --expect-exit-code 0 \
  --expect-stdout-contains "externalized-key"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Secret externalized from compose.yaml to gitignored .env."

