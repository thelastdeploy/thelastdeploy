#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Bind Mount Long Syntax
# Module: docker-compose-storage
# Section: 04-bind-mounts-and-tmpfs-in-compose
# Lab ID: dkr-configure-compose-bind-mount-long-syntax
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-bind-mount-long-syntax"

# Step 1: Write compose.yaml using long-syntax bind mount
student_exec \
  --step-name "Create \$HOME/cs-labs/bind/compose.yaml with long-syntax bind mount" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/bind/compose.yaml\"
name: cs-bind

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - type: bind
        source: ./config
        target: /etc/app
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify /etc/app/app.conf inside app
student_exec \
  --step-name "Start cs-bind and verify /etc/app/app.conf" \
  --cmd "cd \"\$HOME/cs-labs/bind\" && docker compose up -d && docker compose exec -T app cat /etc/app/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "port=7070"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose long-syntax bind mount configured."

