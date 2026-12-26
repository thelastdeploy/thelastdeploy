#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Development Environment Values
# Module: docker-compose-environment-and-profiles
# Section: 04-environment-specific-compose-configuration
# Lab ID: dkr-configure-development-environment-values
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-development-environment-values"

# Step 1: Create dev.env with development settings
student_exec \
  --step-name "Create \$HOME/ce-labs/env-dev/dev.env" \
  --cmd "cat <<'EOF' > \"\$HOME/ce-labs/env-dev/dev.env\"
APP_ENV=development
LOG_LEVEL=debug
HOST_PORT=8094
EOF" \
  --expect-exit-code 0

# Step 2: Start project ce-dev using dev.env
student_exec \
  --step-name "Start ce-dev Compose project using dev.env" \
  --cmd "docker compose -p ce-dev --env-file \"\$HOME/ce-labs/env-dev/dev.env\" -f \"\$HOME/ce-labs/env-dev/compose.yaml\" up -d" \
  --expect-exit-code 0

# Step 3: Verify running web service environment
student_exec \
  --step-name "Verify APP_ENV=development on ce-dev web container" \
  --cmd "docker inspect \"\$(docker compose -p ce-dev ps -q web)\" --format '{{range .Config.Env}}{{println .}}{{end}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP_ENV=development"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Development environment values applied."

