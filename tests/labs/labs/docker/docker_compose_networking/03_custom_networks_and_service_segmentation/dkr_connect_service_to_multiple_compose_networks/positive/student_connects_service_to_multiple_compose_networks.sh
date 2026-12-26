#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Connects Service to Multiple Compose Networks
# Module: docker-compose-networking
# Section: 03-custom-networks-and-service-segmentation
# Lab ID: dkr-connect-service-to-multiple-compose-networks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-connect-service-to-multiple-compose-networks"

# Step 1: Update compose.yaml so api connects to both frontend-net and backend-net
student_exec \
  --step-name "Update \$HOME/cn-labs/multi/compose.yaml to attach api to both networks" \
  --cmd "cat <<'EOF' > \"\$HOME/cn-labs/multi/compose.yaml\"
name: cn-multi

services:
  proxy:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks: [frontend-net]
  api:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks: [frontend-net, backend-net]
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"while true; do nc -l -p 5432; done\"]
    networks: [backend-net]

networks:
  frontend-net:
  backend-net:
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify api reaches db:5432
student_exec \
  --step-name "Start cn-multi and verify api reaches db:5432" \
  --cmd "cd \"\$HOME/cn-labs/multi\" && docker compose up -d && docker compose exec -T api nc -zv -w 2 db 5432" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service 'api' connected to multiple Compose networks."

