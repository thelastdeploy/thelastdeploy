#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Network Reuse Across Compose Projects
# Module: docker-compose-networking
# Section: 05-external-networks-and-network-lifecycle
# Lab ID: dkr-investigate-network-reuse-across-compose-projects
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-network-reuse-across-compose-projects"

# Step 1: Create Project B compose.yaml attached to external cn-shared-bus
student_exec \
  --step-name "Create \$HOME/cn-labs/proj-b/compose.yaml attached to cn-shared-bus" \
  --cmd "mkdir -p \"\$HOME/cn-labs/proj-b\" && cat <<'EOF' > \"\$HOME/cn-labs/proj-b/compose.yaml\"
name: cn-proj-b

services:
  client:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - cn-shared-bus

networks:
  cn-shared-bus:
    external: true
EOF" \
  --expect-exit-code 0

# Step 2: Start Project B and verify cross-project HTTP reachability to backend
student_exec \
  --step-name "Start cn-proj-b and verify client reaches http://backend" \
  --cmd "cd \"\$HOME/cn-labs/proj-b\" && docker compose up -d && docker compose -p cn-proj-b exec -T client wget -qO- http://backend" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cross-project communication over shared external network verified."

