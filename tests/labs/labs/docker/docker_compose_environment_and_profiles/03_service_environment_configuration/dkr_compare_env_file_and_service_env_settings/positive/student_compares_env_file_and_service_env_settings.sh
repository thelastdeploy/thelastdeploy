#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares env_file and Service Env Settings
# Module: docker-compose-environment-and-profiles
# Section: 03-service-environment-configuration
# Lab ID: dkr-compare-env-file-and-service-env-settings
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-env-file-and-service-env-settings"

# Step 1: Start ce-cmp-env in detached mode
student_exec \
  --step-name "Start ce-cmp-env project" \
  --cmd "cd \"\$HOME/ce-labs/cmp-env\" && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Inspect app container env and record SRC and DB_NAME to cmp_env.txt
student_exec \
  --step-name "Inspect runtime env in app and write cmp_env.txt" \
  --cmd "cd \"\$HOME/ce-labs/cmp-env\" && printf 'src=%s\ndb_name=%s\n' \"\$(docker compose exec -T app printenv SRC)\" \"\$(docker compose exec -T app printenv DB_NAME)\" > \"\$HOME/ce-labs/cmp_env.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify cmp_env.txt
student_exec \
  --step-name "Verify cmp_env.txt contents" \
  --cmd "cat \"\$HOME/ce-labs/cmp_env.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "src=compose_override"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: env_file vs environment precedence verified."

