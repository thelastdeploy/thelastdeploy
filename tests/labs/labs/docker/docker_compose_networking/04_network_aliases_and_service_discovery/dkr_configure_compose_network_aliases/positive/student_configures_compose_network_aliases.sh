#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Network Aliases
# Module: docker-compose-networking
# Section: 04-network-aliases-and-service-discovery
# Lab ID: dkr-configure-compose-network-aliases
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-network-aliases"

# Step 1: Write compose.yaml with network-scoped alias payments-api
student_exec \
  --step-name "Create \$HOME/cn-labs/aliases/compose.yaml with alias payments-api" \
  --cmd "mkdir -p \"\$HOME/cn-labs/aliases\" && cat <<'EOF' > \"\$HOME/cn-labs/aliases/compose.yaml\"
name: cn-aliases

services:
  backend:
    image: nginx:alpine
    networks:
      service-net:
        aliases:
          - payments-api
  caller:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - service-net

networks:
  service-net:
    driver: bridge
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify caller reaches http://payments-api
student_exec \
  --step-name "Start cn-aliases and verify caller reaches http://payments-api" \
  --cmd "cd \"\$HOME/cn-labs/aliases\" && docker compose up -d && docker compose exec -T caller wget -qO- http://payments-api" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose network alias 'payments-api' configured and reachable."

