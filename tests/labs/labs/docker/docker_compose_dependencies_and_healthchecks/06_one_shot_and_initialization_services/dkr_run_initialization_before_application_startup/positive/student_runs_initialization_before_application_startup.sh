#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Initialization Before Application Startup
# Module: docker-compose-dependencies-and-healthchecks
# Section: 06-one-shot-and-initialization-services
# Lab ID: dkr-run-initialization-before-application-startup
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-initialization-before-application-startup"

# Step 1: Write compose.yaml with seed-config -> server dependency
student_exec \
  --step-name "Create \$HOME/cdh-labs/init-run/compose.yaml with seed-config -> server" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/init-run/compose.yaml\"
name: cdh-init-run

services:
  seed-config:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"echo config=loaded > /cfg/app.conf\"]
    volumes:
      - cfg-vol:/cfg
  server:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - cfg-vol:/cfg
    depends_on:
      seed-config:
        condition: service_completed_successfully

volumes:
  cfg-vol:
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-init-run project" \
  --cmd "cd \"\$HOME/cdh-labs/init-run\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify /cfg/app.conf inside server
student_exec \
  --step-name "Verify /cfg/app.conf inside server" \
  --cmd "cd \"\$HOME/cdh-labs/init-run\" && docker compose exec -T server cat /cfg/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "config=loaded"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: One-shot initialization ran before application startup."

