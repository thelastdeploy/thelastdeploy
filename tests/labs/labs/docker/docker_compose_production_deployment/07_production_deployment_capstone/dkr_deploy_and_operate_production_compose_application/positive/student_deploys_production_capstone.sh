#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Deploys and Operates Production Compose App
# Module: docker-compose-production-deployment
# Section: 07-production-deployment-capstone
# Lab ID: dkr-deploy-and-operate-production-compose-application
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-deploy-and-operate-production-compose-application"

# Step 1: Create compose.prod.yaml with networks, secrets, restart policy, and edge ports
student_exec \
  --step-name "Create compose.prod.yaml for production capstone" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/capstone/compose.prod.yaml
services:
  backend:
    restart: unless-stopped
    networks:
      - app_internal
    secrets:
      - signing_key
  edge:
    restart: unless-stopped
    ports:
      - \"8107:80\"
    networks:
      - edge_net
      - app_internal

networks:
  edge_net: {}
  app_internal:
    internal: true

secrets:
  signing_key:
    file: ./secrets/signing_key.txt
EOF" \
  --expect-exit-code 0

# Step 2: Validate config -q, deploy with --no-build --wait, and curl http://localhost:8107/
student_exec \
  --step-name "Validate, deploy, and verify production capstone" \
  --cmd "cd \$HOME/cpd-labs/capstone && docker compose -f compose.yaml -f compose.prod.yaml config -q && docker compose -f compose.yaml -f compose.prod.yaml up -d --no-build --wait && sleep 2 && curl -fsS http://localhost:8107/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "capstone-prod-v1"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Capstone production Compose application deployed and verified."

