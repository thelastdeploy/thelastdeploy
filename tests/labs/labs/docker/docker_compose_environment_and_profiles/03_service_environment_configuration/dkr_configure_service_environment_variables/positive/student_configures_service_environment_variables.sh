#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Service Environment Variables
# Module: docker-compose-environment-and-profiles
# Section: 03-service-environment-configuration
# Lab ID: dkr-configure-service-environment-variables
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-service-environment-variables"

# Step 1: Create compose.yaml with LOG_LEVEL and PORT environment variables
student_exec \
  --step-name "Create \$HOME/ce-labs/svc-env/compose.yaml with environment variables" \
  --cmd "mkdir -p \"\$HOME/ce-labs/svc-env\" && cat <<'EOF' > \"\$HOME/ce-labs/svc-env/compose.yaml\"
name: ce-svc-env

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    environment:
      LOG_LEVEL: info
      PORT: \"8080\"
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start ce-svc-env with docker compose up -d" \
  --cmd "cd \"\$HOME/ce-labs/svc-env\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify environment variables inside app container
student_exec \
  --step-name "Verify LOG_LEVEL and PORT inside app container" \
  --cmd "cd \"\$HOME/ce-labs/svc-env\" && docker compose exec app env" \
  --expect-exit-code 0 \
  --expect-stdout-contains "LOG_LEVEL=info"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service environment variables configured."

