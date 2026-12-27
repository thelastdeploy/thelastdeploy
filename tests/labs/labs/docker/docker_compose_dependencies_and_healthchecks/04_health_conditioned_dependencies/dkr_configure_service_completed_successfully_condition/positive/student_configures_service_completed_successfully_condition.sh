#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures service_completed_successfully Condition
# Module: docker-compose-dependencies-and-healthchecks
# Section: 04-health-conditioned-dependencies
# Lab ID: dkr-configure-service-completed-successfully-condition
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-service-completed-successfully-condition"

# Step 1: Write compose.yaml with init job and app waiting on service_completed_successfully
student_exec \
  --step-name "Create \$HOME/cdh-labs/cond-done/compose.yaml with service_completed_successfully" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/cond-done/compose.yaml\"
name: cdh-done

services:
  init:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"echo done > /shared/init.txt\"]
    volumes:
      - shared-vol:/shared
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - shared-vol:/shared
    depends_on:
      init:
        condition: service_completed_successfully

volumes:
  shared-vol:
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-done project" \
  --cmd "cd \"\$HOME/cdh-labs/cond-done\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: service_completed_successfully dependency condition verified."

