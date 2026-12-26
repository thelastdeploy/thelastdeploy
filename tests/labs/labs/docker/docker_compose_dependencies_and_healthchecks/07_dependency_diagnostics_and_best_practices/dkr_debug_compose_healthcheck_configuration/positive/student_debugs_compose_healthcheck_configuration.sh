#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Compose Healthcheck Configuration
# Module: docker-compose-dependencies-and-healthchecks
# Section: 07-dependency-diagnostics-and-best-practices
# Lab ID: dkr-debug-compose-healthcheck-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-compose-healthcheck-configuration"

# Step 1: Inspect State.Health on web to see why it is unhealthy
student_exec \
  --step-name "Inspect State.Health on cdh-hc-bug web container" \
  --cmd "docker inspect \"\$(docker compose -p cdh-hc-bug ps -q web)\" --format '{{json .State.Health}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "unhealthy"

# Step 2: Fix healthcheck in compose.yaml to use wget instead of curl
student_exec \
  --step-name "Update \$HOME/cdh-labs/hc-bug/compose.yaml to use wget healthcheck" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/hc-bug/compose.yaml\"
name: cdh-hc-bug

services:
  web:
    image: nginx:alpine
    healthcheck:
      test: [\"CMD-SHELL\", \"wget -qO- http://localhost:80 >/dev/null || exit 1\"]
      interval: 1s
      retries: 3
EOF" \
  --expect-exit-code 0

# Step 3: Re-apply and wait for web to become healthy
student_exec \
  --step-name "Re-apply cdh-hc-bug and wait for healthy state" \
  --cmd "cd \"\$HOME/cdh-labs/hc-bug\" && docker compose up -d --wait" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose healthcheck probe fixed and service healthy."

