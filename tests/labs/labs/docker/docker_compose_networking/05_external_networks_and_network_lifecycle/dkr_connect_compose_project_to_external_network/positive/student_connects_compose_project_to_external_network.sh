#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Connects Compose Project to External Network
# Module: docker-compose-networking
# Section: 05-external-networks-and-network-lifecycle
# Lab ID: dkr-connect-compose-project-to-external-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-connect-compose-project-to-external-network"

# Step 1: Write compose.yaml referencing external shared-backbone network
student_exec \
  --step-name "Create \$HOME/cn-labs/ext/compose.yaml with external shared-backbone" \
  --cmd "mkdir -p \"\$HOME/cn-labs/ext\" && cat <<'EOF' > \"\$HOME/cn-labs/ext/compose.yaml\"
name: cn-ext

services:
  worker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - shared-backbone

networks:
  shared-backbone:
    external: true
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cn-ext project" \
  --cmd "cd \"\$HOME/cn-labs/ext\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose project connected to external network 'shared-backbone'."

