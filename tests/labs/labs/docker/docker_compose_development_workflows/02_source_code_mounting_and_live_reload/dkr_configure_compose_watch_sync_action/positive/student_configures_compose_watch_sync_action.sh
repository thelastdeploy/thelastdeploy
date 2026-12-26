#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Watch Sync Action
# Module: docker-compose-development-workflows
# Section: 02-source-code-mounting-and-live-reload
# Lab ID: dkr-configure-compose-watch-sync-action
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-watch-sync-action"

# Step 1: Write compose.yaml with develop.watch sync and ignore: ["*.tmp"]
student_exec \
  --step-name "Create \$HOME/cdw-labs/watch-sync/compose.yaml with sync and ignore rules" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/watch-sync/compose.yaml\"
name: cdw-watch-sync

services:
  web:
    image: nginx:alpine
    develop:
      watch:
        - action: sync
          path: ./html
          target: /usr/share/nginx/html
          ignore:
            - \"*.tmp\"
EOF" \
  --expect-exit-code 0

# Step 2: Validate configuration quietly
student_exec \
  --step-name "Validate watch-sync compose.yaml with config --quiet" \
  --cmd "cd \"\$HOME/cdw-labs/watch-sync\" && docker compose config --quiet" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose watch sync action and ignore rules configured."

