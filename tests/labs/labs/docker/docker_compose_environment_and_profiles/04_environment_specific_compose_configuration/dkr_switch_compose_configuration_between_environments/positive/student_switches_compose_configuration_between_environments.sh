#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Switches Compose Configuration Between Environments
# Module: docker-compose-environment-and-profiles
# Section: 04-environment-specific-compose-configuration
# Lab ID: dkr-switch-compose-configuration-between-environments
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-switch-compose-configuration-between-environments"

# Step 1: Render compose.yaml with dev.env and staging.env
student_exec \
  --step-name "Render switch_dev.json and switch_staging.json" \
  --cmd "cd \"\$HOME/ce-labs/switch\" && docker compose --env-file dev.env config --format json > \"\$HOME/ce-labs/switch_dev.json\" && docker compose --env-file staging.env config --format json > \"\$HOME/ce-labs/switch_staging.json\"" \
  --expect-exit-code 0

# Step 2: Self-verify rendered JSON files
student_exec \
  --step-name "Verify ENV_MODE values in rendered JSON files" \
  --cmd "jq -r '.services.app.environment.ENV_MODE' \"\$HOME/ce-labs/switch_dev.json\" \"\$HOME/ce-labs/switch_staging.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "staging"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Switched Compose configuration cleanly between environments."

