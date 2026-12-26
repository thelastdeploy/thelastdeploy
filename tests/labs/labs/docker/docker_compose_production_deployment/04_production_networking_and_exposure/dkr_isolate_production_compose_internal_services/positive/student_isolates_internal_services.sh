#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Isolates Production Compose Internal Services
# Module: docker-compose-production-deployment
# Section: 04-production-networking-and-exposure
# Lab ID: dkr-isolate-production-compose-internal-services
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-isolate-production-compose-internal-services"

# Step 1: Configure public_edge and app_internal (internal: true) networks
student_exec \
  --step-name "Configure isolated app_internal network in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/isolate-net/compose.yaml
services:
  proxy:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
    networks:
      - public_edge
      - app_internal
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
    networks:
      - app_internal

networks:
  public_edge:
  app_internal:
    internal: true
EOF" \
  --expect-exit-code 0

# Step 2: Start stack
student_exec \
  --step-name "Start isolated network stack" \
  --cmd "cd \$HOME/cpd-labs/isolate-net && docker compose up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Internal service 'db' isolated on internal: true network."

