#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Compose Service Dependency
# Module: docker-compose-dependencies-and-healthchecks
# Section: 02-depends-on-and-startup-order
# Lab ID: dkr-define-compose-service-dependency
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-compose-service-dependency"

# Step 1: Write compose.yaml with api depending on db
student_exec \
  --step-name "Create \$HOME/cdh-labs/dep/compose.yaml with depends_on: [db]" \
  --cmd "mkdir -p \"\$HOME/cdh-labs/dep\" && cat <<'EOF' > \"\$HOME/cdh-labs/dep/compose.yaml\"
name: cdh-dep

services:
  db:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  api:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    depends_on:
      - db
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-dep project" \
  --cmd "cd \"\$HOME/cdh-labs/dep\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service dependency defined and running."

