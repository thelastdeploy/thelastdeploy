#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Compose .env File
# Module: docker-compose-environment-and-profiles
# Section: 02-env-files-and-configuration-sources
# Lab ID: dkr-create-compose-env-file
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-compose-env-file"

# Step 1: Create .env file in $HOME/ce-labs/dotenv
student_exec \
  --step-name "Create \$HOME/ce-labs/dotenv/.env with TAG and APP_ENV" \
  --cmd "cat <<'EOF' > \"\$HOME/ce-labs/dotenv/.env\"
TAG=3.18.5
APP_ENV=staging
EOF" \
  --expect-exit-code 0

# Step 2: Render resolved JSON from $HOME/ce-labs/dotenv
student_exec \
  --step-name "Render dotenv_rendered.json using .env" \
  --cmd "cd \"\$HOME/ce-labs/dotenv\" && docker compose config --format json > \"\$HOME/ce-labs/dotenv_rendered.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify interpolated values
student_exec \
  --step-name "Verify interpolated values in dotenv_rendered.json" \
  --cmd "jq -r '.services.web.image, .services.web.environment.APP_ENV' \"\$HOME/ce-labs/dotenv_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "staging"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: .env file created and interpolated."

