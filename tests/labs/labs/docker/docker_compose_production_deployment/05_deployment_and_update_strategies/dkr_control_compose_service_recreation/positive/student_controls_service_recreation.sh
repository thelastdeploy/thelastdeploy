#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Controls Compose Service Recreation
# Module: docker-compose-production-deployment
# Section: 05-deployment-and-update-strategies
# Lab ID: dkr-control-compose-service-recreation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-control-compose-service-recreation"

# Step 1: Update API_REV to "2" in compose.yaml
student_exec \
  --step-name "Update API_REV to 2 in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/control-recreate/compose.yaml
services:
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
  api:
    image: alpine:3.18.5
    depends_on:
      - db
    environment:
      API_REV: \"2\"
    command: [\"sh\", \"-c\", \"sleep infinity\"]
EOF" \
  --expect-exit-code 0

# Step 2: Recreate only api with --no-deps
student_exec \
  --step-name "Recreate only api with --no-deps" \
  --cmd "cd \$HOME/cpd-labs/control-recreate && docker compose up -d --no-deps api" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service 'api' recreated with --no-deps while 'db' remained untouched."

