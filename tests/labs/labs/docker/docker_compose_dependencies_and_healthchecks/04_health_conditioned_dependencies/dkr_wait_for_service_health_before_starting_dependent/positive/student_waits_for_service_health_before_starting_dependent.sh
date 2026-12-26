#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Waits for Service Health Before Starting Dependent
# Module: docker-compose-dependencies-and-healthchecks
# Section: 04-health-conditioned-dependencies
# Lab ID: dkr-wait-for-service-health-before-starting-dependent
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-wait-for-service-health-before-starting-dependent"

# Step 1: Write compose.yaml with db healthcheck and api waiting on service_healthy
student_exec \
  --step-name "Create \$HOME/cdh-labs/cond-healthy/compose.yaml with service_healthy" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/cond-healthy/compose.yaml\"
name: cdh-healthy

services:
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep 2 && touch /tmp/db-ready && sleep 1000\"]
    healthcheck:
      test: [\"CMD\", \"test\", \"-f\", \"/tmp/db-ready\"]
      interval: 1s
      retries: 5
  api:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    depends_on:
      db:
        condition: service_healthy
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode (Compose waits for db healthy before starting api)
student_exec \
  --step-name "Start cdh-healthy project" \
  --cmd "cd \"\$HOME/cdh-labs/cond-healthy\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dependent service waited for service_healthy."

