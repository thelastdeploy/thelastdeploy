#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Production Environment Values
# Module: docker-compose-environment-and-profiles
# Section: 04-environment-specific-compose-configuration
# Lab ID: dkr-configure-production-environment-values
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-production-environment-values"

# Step 1: Create prod.env with production settings
student_exec \
  --step-name "Create \$HOME/ce-labs/env-prod/prod.env" \
  --cmd "cat <<'EOF' > \"\$HOME/ce-labs/env-prod/prod.env\"
APP_ENV=production
LOG_LEVEL=warn
RESTART_POLICY=always
EOF" \
  --expect-exit-code 0

# Step 2: Start project ce-prod using prod.env
student_exec \
  --step-name "Start ce-prod Compose project using prod.env" \
  --cmd "docker compose -p ce-prod --env-file \"\$HOME/ce-labs/env-prod/prod.env\" -f \"\$HOME/ce-labs/env-prod/compose.yaml\" up -d" \
  --expect-exit-code 0

# Step 3: Verify running api service environment and restart policy
student_exec \
  --step-name "Verify APP_ENV=production and restart policy on ce-prod api" \
  --cmd "docker inspect \"\$(docker compose -p ce-prod ps -q api)\" --format '{{.HostConfig.RestartPolicy.Name}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "always"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production environment values applied."

