#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Network Names and Lifecycle
# Module: docker-compose-networking
# Section: 05-external-networks-and-network-lifecycle
# Lab ID: dkr-configure-compose-network-names-and-lifecycle
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-network-names-and-lifecycle"

# Step 1: Write compose.yaml with explicit network name custom-company-bus
student_exec \
  --step-name "Create \$HOME/cn-labs/named/compose.yaml with custom-company-bus" \
  --cmd "mkdir -p \"\$HOME/cn-labs/named\" && cat <<'EOF' > \"\$HOME/cn-labs/named/compose.yaml\"
name: cn-named

services:
  node:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - bus

networks:
  bus:
    name: custom-company-bus
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cn-named project" \
  --cmd "cd \"\$HOME/cn-labs/named\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Explicit Compose network name 'custom-company-bus' configured."

