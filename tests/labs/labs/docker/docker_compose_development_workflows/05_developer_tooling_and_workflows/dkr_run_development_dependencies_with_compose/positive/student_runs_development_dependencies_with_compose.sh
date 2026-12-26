#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Development Dependencies With Compose
# Module: docker-compose-development-workflows
# Section: 05-developer-tooling-and-workflows
# Lab ID: dkr-run-development-dependencies-with-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-development-dependencies-with-compose"

# Step 1: Start only cache and queue services in detached mode
student_exec \
  --step-name "Start only cache and queue services in \$HOME/cdw-labs/dev-deps" \
  --cmd "cd \"\$HOME/cdw-labs/dev-deps\" && docker compose up -d cache queue" \
  --expect-exit-code 0

# Step 2: Verify cache and queue are running and app is not
student_exec \
  --step-name "Verify running services via docker compose ps" \
  --cmd "cd \"\$HOME/cdw-labs/dev-deps\" && docker compose ps --status running --services" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cache"

# Step 3: Verify cache responds on http://localhost:8095/
student_exec \
  --step-name "Verify cache responds on http://localhost:8095/" \
  --cmd "curl -fsS http://localhost:8095/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Only dependency services 'cache' and 'queue' are running."

