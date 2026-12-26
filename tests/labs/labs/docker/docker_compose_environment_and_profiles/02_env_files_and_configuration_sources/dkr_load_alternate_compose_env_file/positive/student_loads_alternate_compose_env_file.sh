#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Loads Alternate Compose Env File
# Module: docker-compose-environment-and-profiles
# Section: 02-env-files-and-configuration-sources
# Lab ID: dkr-load-alternate-compose-env-file
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-load-alternate-compose-env-file"

# Step 1: Render configuration using --env-file qa.env
student_exec \
  --step-name "Render Compose config using --env-file qa.env" \
  --cmd "docker compose --env-file \"\$HOME/ce-labs/alt-env/qa.env\" -f \"\$HOME/ce-labs/alt-env/compose.yaml\" config --format json > \"\$HOME/ce-labs/alt_rendered.json\"" \
  --expect-exit-code 0

# Step 2: Self-verify rendered JSON
student_exec \
  --step-name "Verify APP_ENV=qa in alt_rendered.json" \
  --cmd "jq -r '.services.web.environment.APP_ENV' \"\$HOME/ce-labs/alt_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "qa"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Alternate --env-file loaded and rendered."

