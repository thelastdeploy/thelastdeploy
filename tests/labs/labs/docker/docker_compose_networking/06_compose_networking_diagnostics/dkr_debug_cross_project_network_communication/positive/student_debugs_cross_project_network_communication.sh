#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Cross-Project Network Communication
# Module: docker-compose-networking
# Section: 06-compose-networking-diagnostics
# Lab ID: dkr-debug-cross-project-network-communication
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-cross-project-network-communication"

# Step 1: Update cross-p2/compose.yaml to attach worker to external cn-cross-bus
student_exec \
  --step-name "Attach worker to external cn-cross-bus in \$HOME/cn-labs/cross-p2/compose.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cn-labs/cross-p2/compose.yaml\"
name: cn-p2

services:
  worker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - cn-cross-bus

networks:
  cn-cross-bus:
    external: true
EOF" \
  --expect-exit-code 0

# Step 2: Re-apply cn-p2 and verify worker reaches http://api
student_exec \
  --step-name "Re-apply cn-p2 and verify worker reaches http://api" \
  --cmd "cd \"\$HOME/cn-labs/cross-p2\" && docker compose up -d && docker compose -p cn-p2 exec -T worker wget -qO- http://api" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cross-project Compose network communication restored."

