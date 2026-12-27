#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Application Source Into Compose
# Module: docker-compose-development-workflows
# Section: 02-source-code-mounting-and-live-reload
# Lab ID: dkr-mount-application-source-into-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-application-source-into-compose"

# Step 1: Write compose.yaml bind-mounting ./src to /usr/share/nginx/html
student_exec \
  --step-name "Create \$HOME/cdw-labs/src-mount/compose.yaml with source bind mount" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/src-mount/compose.yaml\"
name: cdw-src

services:
  web:
    image: nginx:alpine
    ports:
      - \"8097:80\"
    volumes:
      - ./src:/usr/share/nginx/html
EOF" \
  --expect-exit-code 0

# Step 2: Start project, update index.html to v2, and verify http://localhost:8097
student_exec \
  --step-name "Start cdw-src, update index.html to v2, and verify HTTP response" \
  --cmd "cd \"\$HOME/cdw-labs/src-mount\" && docker compose up -d && echo '<h1>v2</h1>' > \"\$HOME/cdw-labs/src-mount/src/index.html\" && sleep 2 && curl -sf --retry 5 --retry-delay 1 --retry-connrefused http://localhost:8097" \
  --expect-exit-code 0 \
  --expect-stdout-contains "<h1>v2</h1>"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Source code bind-mounted and live-updated."

