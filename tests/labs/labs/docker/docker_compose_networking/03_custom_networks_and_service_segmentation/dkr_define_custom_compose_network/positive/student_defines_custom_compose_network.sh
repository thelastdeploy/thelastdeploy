#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Custom Compose Network
# Module: docker-compose-networking
# Section: 03-custom-networks-and-service-segmentation
# Lab ID: dkr-define-custom-compose-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-custom-compose-network"

# Step 1: Write compose.yaml declaring app-net bridge network
student_exec \
  --step-name "Create \$HOME/cn-labs/custom/compose.yaml with app-net" \
  --cmd "mkdir -p \"\$HOME/cn-labs/custom\" && cat <<'EOF' > \"\$HOME/cn-labs/custom/compose.yaml\"
name: cn-custom

services:
  web:
    image: nginx:alpine
    networks:
      - app-net

networks:
  app-net:
    driver: bridge
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cn-custom project" \
  --cmd "cd \"\$HOME/cn-labs/custom\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom Compose network defined and attached."

