#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Production Edge Service
# Module: docker-compose-production-deployment
# Section: 04-production-networking-and-exposure
# Lab ID: dkr-configure-production-edge-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-production-edge-service"

# Step 1: Add edge nginx reverse proxy service to compose.yaml
student_exec \
  --step-name "Add edge reverse proxy service to compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/edge-proxy/compose.yaml
services:
  edge:
    image: nginx:alpine
    ports:
      - \"8102:80\"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
    networks:
      - edge_net
      - internal_net
  backend:
    image: nginx:alpine
    volumes:
      - ./html:/usr/share/nginx/html:ro
    networks:
      - internal_net

networks:
  edge_net:
  internal_net:
    internal: true
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and verify http://localhost:8102/
student_exec \
  --step-name "Start stack and curl edge proxy" \
  --cmd "cd \$HOME/cpd-labs/edge-proxy && docker compose up -d && sleep 2 && curl -fsS http://localhost:8102/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "backend-prod-ok"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production edge reverse proxy serving internal backend."

