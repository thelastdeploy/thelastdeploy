#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Restart Policy
# Module: docker-compose-dependencies-and-healthchecks
# Section: 05-restart-and-failure-behavior
# Lab ID: dkr-configure-compose-restart-policy
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-restart-policy"

# Step 1: Write compose.yaml with restart: unless-stopped
student_exec \
  --step-name "Create \$HOME/cdh-labs/restart/compose.yaml with restart: unless-stopped" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/restart/compose.yaml\"
name: cdh-restart

services:
  worker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    restart: unless-stopped
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-restart project" \
  --cmd "cd \"\$HOME/cdh-labs/restart\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose restart policy 'unless-stopped' verified."

