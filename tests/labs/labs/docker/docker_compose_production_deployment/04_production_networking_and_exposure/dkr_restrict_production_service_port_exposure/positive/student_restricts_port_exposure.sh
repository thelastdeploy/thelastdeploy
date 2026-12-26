#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Production Service Port Exposure
# Module: docker-compose-production-deployment
# Section: 04-production-networking-and-exposure
# Lab ID: dkr-restrict-production-service-port-exposure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restrict-production-service-port-exposure"

# Step 1: Remove port from internal-admin and bind metrics to 127.0.0.1:8103:80
student_exec \
  --step-name "Restrict ports in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/restrict-ports/compose.yaml
services:
  internal-admin:
    image: nginx:alpine
  metrics:
    image: nginx:alpine
    ports:
      - \"127.0.0.1:8103:80\"
EOF" \
  --expect-exit-code 0

# Step 2: Recreate stack
student_exec \
  --step-name "Recreate stack with restricted ports" \
  --cmd "cd \$HOME/cpd-labs/restrict-ports && docker compose up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service port exposure restricted cleanly."

