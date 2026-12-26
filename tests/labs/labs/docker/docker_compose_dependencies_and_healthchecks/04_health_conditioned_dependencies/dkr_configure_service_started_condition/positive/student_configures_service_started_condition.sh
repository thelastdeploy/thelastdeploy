#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures service_started Condition
# Module: docker-compose-dependencies-and-healthchecks
# Section: 04-health-conditioned-dependencies
# Lab ID: dkr-configure-service-started-condition
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-service-started-condition"

# Step 1: Write compose.yaml with long-syntax service_started condition
student_exec \
  --step-name "Create \$HOME/cdh-labs/cond-started/compose.yaml with service_started" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/cond-started/compose.yaml\"
name: cdh-started

services:
  broker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  worker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    depends_on:
      broker:
        condition: service_started
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-started project" \
  --cmd "cd \"\$HOME/cdh-labs/cond-started\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: service_started dependency condition configured."

