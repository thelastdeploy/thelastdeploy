#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Compose Readiness Race Condition
# Module: docker-compose-dependencies-and-healthchecks
# Section: 07-dependency-diagnostics-and-best-practices
# Lab ID: dkr-diagnose-compose-readiness-race-condition
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-compose-readiness-race-condition"

# Step 1: Update compose.yaml to add healthcheck on db and service_healthy on web
student_exec \
  --step-name "Update \$HOME/cdh-labs/race/compose.yaml with healthcheck and service_healthy" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/race/compose.yaml\"
name: cdh-race

services:
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep 3 && touch /shared/db-up && sleep 1000\"]
    volumes: [race-vol:/shared]
    healthcheck:
      test: [\"CMD\", \"test\", \"-f\", \"/shared/db-up\"]
      interval: 1s
      retries: 10
  web:
    image: alpine:3.18.5
    depends_on:
      db:
        condition: service_healthy
    command: [\"sh\", \"-c\", \"test -f /shared/db-up || exit 1; sleep 1000\"]
    volumes: [race-vol:/shared]

volumes:
  race-vol:
EOF" \
  --expect-exit-code 0

# Step 2: Re-apply stack in detached mode
student_exec \
  --step-name "Re-apply cdh-race stack with docker compose up -d" \
  --cmd "cd \"\$HOME/cdh-labs/race\" && docker compose up -d --wait" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Readiness race condition resolved with healthcheck + service_healthy."

