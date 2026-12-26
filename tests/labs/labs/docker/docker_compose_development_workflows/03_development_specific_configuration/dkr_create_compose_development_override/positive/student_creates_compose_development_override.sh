#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Compose Development Override
# Module: docker-compose-development-workflows
# Section: 03-development-specific-configuration
# Lab ID: dkr-create-compose-development-override
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-compose-development-override"

# Step 1: Create compose.override.yaml with APP_ENV=development and DEBUG=true
student_exec \
  --step-name "Create \$HOME/cdw-labs/override/compose.override.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/override/compose.override.yaml\"
services:
  api:
    environment:
      APP_ENV: development
      DEBUG: \"true\"
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdw-ovr project with automatic override" \
  --cmd "cd \"\$HOME/cdw-labs/override\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose development override applied."

