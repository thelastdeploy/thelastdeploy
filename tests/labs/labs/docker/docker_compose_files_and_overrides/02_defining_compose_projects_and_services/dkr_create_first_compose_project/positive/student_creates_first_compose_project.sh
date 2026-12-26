#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates First Compose Project
# Module: docker-compose-files-and-overrides
# Section: 02-defining-compose-projects-and-services
# Lab ID: dkr-create-first-compose-project
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-first-compose-project"

# Step 1: Write compose.yaml without version field
student_exec \
  --step-name "Create \$HOME/cmp-labs/first/compose.yaml with web service" \
  --cmd "mkdir -p \"\$HOME/cmp-labs/first\" && cat <<'EOF' > \"\$HOME/cmp-labs/first/compose.yaml\"
services:
  web:
    image: nginx:alpine
    ports:
      - \"8090:80\"
EOF" \
  --expect-exit-code 0

# Step 2: Start Compose project in detached mode
student_exec \
  --step-name "Start Compose project with docker compose up -d" \
  --cmd "cd \"\$HOME/cmp-labs/first\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify HTTP response on localhost:8090
student_exec \
  --step-name "Verify HTTP response on http://localhost:8090" \
  --cmd "curl -sf http://localhost:8090" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: First Compose project created and running."

