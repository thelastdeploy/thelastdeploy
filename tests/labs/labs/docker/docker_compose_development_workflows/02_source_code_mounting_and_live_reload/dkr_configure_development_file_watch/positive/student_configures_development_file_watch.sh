#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Development File Watch
# Module: docker-compose-development-workflows
# Section: 02-source-code-mounting-and-live-reload
# Lab ID: dkr-configure-development-file-watch
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-development-file-watch"

# Step 1: Write compose.yaml with develop.watch sync+restart rule
student_exec \
  --step-name "Create \$HOME/cdw-labs/watch/compose.yaml with develop.watch sync+restart" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/watch/compose.yaml\"
name: cdw-watch

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    develop:
      watch:
        - action: sync+restart
          path: ./src
          target: /app/src
EOF" \
  --expect-exit-code 0

# Step 2: Validate configuration quietly
student_exec \
  --step-name "Validate watch compose.yaml with config --quiet" \
  --cmd "cd \"\$HOME/cdw-labs/watch\" && docker compose config --quiet" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose develop.watch sync+restart configured."

