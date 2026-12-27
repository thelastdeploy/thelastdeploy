#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Read-Only Compose Mounts
# Module: docker-compose-storage
# Section: 04-bind-mounts-and-tmpfs-in-compose
# Lab ID: dkr-configure-read-only-compose-mounts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-read-only-compose-mounts"

# Step 1: Write compose.yaml with read-only bind mount
student_exec \
  --step-name "Create \$HOME/cs-labs/ro/compose.yaml with read-only bind mount" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/ro/compose.yaml\"
name: cs-ro

services:
  web:
    image: nginx:alpine
    volumes:
      - type: bind
        source: ./html
        target: /usr/share/nginx/html
        read_only: true
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify index.html inside web
student_exec \
  --step-name "Start cs-ro and verify /usr/share/nginx/html/index.html" \
  --cmd "cd \"\$HOME/cs-labs/ro\" && docker compose up -d && docker compose exec -T web cat /usr/share/nginx/html/index.html" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ro-ok"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Read-only Compose mount configured."

