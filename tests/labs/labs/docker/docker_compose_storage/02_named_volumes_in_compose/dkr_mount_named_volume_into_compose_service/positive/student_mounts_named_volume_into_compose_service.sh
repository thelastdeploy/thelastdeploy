#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Named Volume Into Compose Service
# Module: docker-compose-storage
# Section: 02-named-volumes-in-compose
# Lab ID: dkr-mount-named-volume-into-compose-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-named-volume-into-compose-service"

# Step 1: Write compose.yaml using long volume syntax
student_exec \
  --step-name "Create \$HOME/cs-labs/mount/compose.yaml using long volume syntax" \
  --cmd "mkdir -p \"\$HOME/cs-labs/mount\" && cat <<'EOF' > \"\$HOME/cs-labs/mount/compose.yaml\"
name: cs-mount

services:
  web:
    image: nginx:alpine
    volumes:
      - type: volume
        source: web-content
        target: /usr/share/nginx/html

volumes:
  web-content:
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cs-mount project" \
  --cmd "cd \"\$HOME/cs-labs/mount\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Named volume mounted with long syntax."

