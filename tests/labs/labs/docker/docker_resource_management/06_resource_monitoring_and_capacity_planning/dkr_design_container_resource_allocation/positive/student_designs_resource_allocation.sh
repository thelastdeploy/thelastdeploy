#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Designs Container Resource Allocation
# Module: docker-resource-management
# Section: 06-resource-monitoring-and-capacity-planning
# Lab ID: dkr-design-container-resource-allocation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-design-container-resource-allocation"

# Step 1: Configure CPU, memory, and PID limits for api and worker in compose.yaml
student_exec \
  --step-name "Configure resource limits in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/res-labs/capacity/compose.yaml
services:
  api:
    image: alpine:3.18.5
    cpus: 0.5
    mem_limit: 64m
    pids_limit: 32
    command: [\"sh\", \"-c\", \"sleep infinity\"]
  worker:
    image: alpine:3.18.5
    cpus: 0.25
    mem_limit: 32m
    pids_limit: 16
    command: [\"sh\", \"-c\", \"sleep infinity\"]
EOF" \
  --expect-exit-code 0

# Step 2: Start Compose stack
student_exec \
  --step-name "Deploy resource-bounded Compose stack" \
  --cmd "cd \$HOME/res-labs/capacity && docker compose up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose resource allocation configured and verified for api and worker."

