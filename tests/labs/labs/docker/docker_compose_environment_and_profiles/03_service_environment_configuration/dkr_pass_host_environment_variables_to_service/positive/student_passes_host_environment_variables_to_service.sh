#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Passes Host Environment Variables to Service
# Module: docker-compose-environment-and-profiles
# Section: 03-service-environment-configuration
# Lab ID: dkr-pass-host-environment-variables-to-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pass-host-environment-variables-to-service"

# Step 1: Create compose.yaml using pass-through environment syntax
student_exec \
  --step-name "Create \$HOME/ce-labs/passthrough/compose.yaml with HOST_TOKEN pass-through" \
  --cmd "mkdir -p \"\$HOME/ce-labs/passthrough\" && cat <<'EOF' > \"\$HOME/ce-labs/passthrough/compose.yaml\"
name: ce-passthrough

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    environment:
      - HOST_TOKEN
EOF" \
  --expect-exit-code 0

# Step 2: Start project with HOST_TOKEN=xyz-999
student_exec \
  --step-name "Start ce-passthrough with HOST_TOKEN=xyz-999" \
  --cmd "cd \"\$HOME/ce-labs/passthrough\" && HOST_TOKEN=xyz-999 docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify HOST_TOKEN inside app container
student_exec \
  --step-name "Verify HOST_TOKEN=xyz-999 inside app container" \
  --cmd "cd \"\$HOME/ce-labs/passthrough\" && docker compose exec app env" \
  --expect-exit-code 0 \
  --expect-stdout-contains "HOST_TOKEN=xyz-999"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host environment variable passed through to service."

