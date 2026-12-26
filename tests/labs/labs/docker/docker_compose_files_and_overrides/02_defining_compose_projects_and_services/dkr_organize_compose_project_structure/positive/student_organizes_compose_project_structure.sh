#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Organizes Compose Project Structure
# Module: docker-compose-files-and-overrides
# Section: 02-defining-compose-projects-and-services
# Lab ID: dkr-organize-compose-project-structure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-organize-compose-project-structure"

# Step 1: Write compose.yaml with top-level name and api/proxy services
student_exec \
  --step-name "Create \$HOME/cmp-labs/org/compose.yaml with name cmp-org-app" \
  --cmd "mkdir -p \"\$HOME/cmp-labs/org\" && cat <<'EOF' > \"\$HOME/cmp-labs/org/compose.yaml\"
name: cmp-org-app

services:
  api:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  proxy:
    image: nginx:alpine
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cmp-org-app Compose project" \
  --cmd "cd \"\$HOME/cmp-labs/org\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify running services
student_exec \
  --step-name "Verify api and proxy services are running" \
  --cmd "cd \"\$HOME/cmp-labs/org\" && docker compose ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "proxy"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose project structure and top-level name verified."

