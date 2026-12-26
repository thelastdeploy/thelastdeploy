#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Multiple Service Dependencies
# Module: docker-compose-dependencies-and-healthchecks
# Section: 02-depends-on-and-startup-order
# Lab ID: dkr-configure-multiple-service-dependencies
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-multiple-service-dependencies"

# Step 1: Write compose.yaml with web depending on db and cache
student_exec \
  --step-name "Create \$HOME/cdh-labs/multi-dep/compose.yaml with multiple depends_on" \
  --cmd "mkdir -p \"\$HOME/cdh-labs/multi-dep\" && cat <<'EOF' > \"\$HOME/cdh-labs/multi-dep/compose.yaml\"
name: cdh-multi

services:
  db:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  cache:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  web:
    image: nginx:alpine
    depends_on:
      - db
      - cache
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-multi project" \
  --cmd "cd \"\$HOME/cdh-labs/multi-dep\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multiple Compose service dependencies configured."

