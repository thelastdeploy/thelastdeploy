#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Recreates Failed Production Service
# Module: docker-compose-production-deployment
# Section: 06-production-operations-and-maintenance
# Lab ID: dkr-recreate-failed-production-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-recreate-failed-production-service"

# Step 1: Inspect logs of failing worker service
student_exec \
  --step-name "Inspect worker logs" \
  --cmd "cd \$HOME/cpd-labs/failed-svc && docker compose logs worker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "FATAL: missing WORKER_MODE"

# Step 2: Fix worker command and WORKER_MODE=active in compose.yaml and recreate
student_exec \
  --step-name "Fix worker config and recreate worker" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/failed-svc/compose.yaml
services:
  api:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
  worker:
    image: alpine:3.18.5
    environment:
      WORKER_MODE: active
    command: [\"sh\", \"-c\", \"sleep infinity\"]
EOF
cd \$HOME/cpd-labs/failed-svc && docker compose up -d --force-recreate worker" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Failed 'worker' service diagnosed, fixed, and recreated."

