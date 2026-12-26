#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Healthcheck Interval and Retries
# Module: docker-compose-dependencies-and-healthchecks
# Section: 03-healthchecks-and-health-status
# Lab ID: dkr-configure-healthcheck-interval-and-retries
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-healthcheck-interval-and-retries"

# Step 1: Write compose.yaml with interval: 3s and retries: 4
student_exec \
  --step-name "Create \$HOME/cdh-labs/hc-tune/compose.yaml with interval 3s and retries 4" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/hc-tune/compose.yaml\"
name: cdh-hc-tune

services:
  svc:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"touch /tmp/ok && sleep 1000\"]
    healthcheck:
      test: [\"CMD\", \"test\", \"-f\", \"/tmp/ok\"]
      interval: 3s
      retries: 4
EOF" \
  --expect-exit-code 0

# Step 2: Start project and wait for healthy state
student_exec \
  --step-name "Start cdh-hc-tune and wait for svc to become healthy" \
  --cmd "cd \"\$HOME/cdh-labs/hc-tune\" && docker compose up -d --wait" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Healthcheck interval and retries configured."

