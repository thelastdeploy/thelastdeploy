#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Container Healthcheck in Compose
# Module: docker-compose-dependencies-and-healthchecks
# Section: 03-healthchecks-and-health-status
# Lab ID: dkr-define-container-healthcheck-in-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-container-healthcheck-in-compose"

# Step 1: Write compose.yaml with nginx healthcheck
student_exec \
  --step-name "Create \$HOME/cdh-labs/hc/compose.yaml with web healthcheck" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/hc/compose.yaml\"
name: cdh-hc

services:
  web:
    image: nginx:alpine
    healthcheck:
      test: [\"CMD-SHELL\", \"wget -qO- http://localhost:80 >/dev/null || exit 1\"]
      interval: 2s
      timeout: 2s
      retries: 3
EOF" \
  --expect-exit-code 0

# Step 2: Start project and wait for healthy state
student_exec \
  --step-name "Start cdh-hc and wait for web to become healthy" \
  --cmd "cd \"\$HOME/cdh-labs/hc\" && docker compose up -d --wait" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container healthcheck defined and healthy."

