#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Multiple Compose Services
# Module: docker-compose-files-and-overrides
# Section: 02-defining-compose-projects-and-services
# Lab ID: dkr-define-multiple-compose-services
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-multiple-compose-services"

# Step 1: Write compose.yaml with web and worker services
student_exec \
  --step-name "Create \$HOME/cmp-labs/multi/compose.yaml with web and worker" \
  --cmd "mkdir -p \"\$HOME/cmp-labs/multi\" && cat <<'EOF' > \"\$HOME/cmp-labs/multi/compose.yaml\"
services:
  web:
    image: nginx:alpine
  worker:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
EOF" \
  --expect-exit-code 0

# Step 2: Start both services in detached mode
student_exec \
  --step-name "Start multi-service Compose stack" \
  --cmd "cd \"\$HOME/cmp-labs/multi\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify both services are running
student_exec \
  --step-name "Verify services via docker compose ps" \
  --cmd "cd \"\$HOME/cmp-labs/multi\" && docker compose ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "worker"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multiple Compose services defined and running."

