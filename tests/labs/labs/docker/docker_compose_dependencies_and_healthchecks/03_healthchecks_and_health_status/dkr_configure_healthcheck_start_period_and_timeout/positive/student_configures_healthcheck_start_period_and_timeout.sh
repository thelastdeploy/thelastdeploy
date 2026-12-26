#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Healthcheck start_period and timeout
# Module: docker-compose-dependencies-and-healthchecks
# Section: 03-healthchecks-and-health-status
# Lab ID: dkr-configure-healthcheck-start-period-and-timeout
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-healthcheck-start-period-and-timeout"

# Step 1: Write compose.yaml with start_period: 5s and timeout: 2s
student_exec \
  --step-name "Create \$HOME/cdh-labs/hc-start/compose.yaml with start_period 5s and timeout 2s" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/hc-start/compose.yaml\"
name: cdh-hc-start

services:
  slow-svc:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep 3 && touch /tmp/ready && sleep 1000\"]
    healthcheck:
      test: [\"CMD\", \"test\", \"-f\", \"/tmp/ready\"]
      interval: 1s
      timeout: 2s
      retries: 3
      start_period: 5s
EOF" \
  --expect-exit-code 0

# Step 2: Start project and wait for healthy state
student_exec \
  --step-name "Start cdh-hc-start and wait for slow-svc to become healthy" \
  --cmd "cd \"\$HOME/cdh-labs/hc-start\" && docker compose up -d --wait" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Healthcheck start_period and timeout configured."

