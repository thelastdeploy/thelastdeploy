#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Rootless Port Publishing
# Module: docker-rootless-and-user-namespaces
# Section: 04-rootless-networking-and-storage
# Lab ID: dkr-investigate-rootless-port-publishing
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-rootless-port-publishing"

# Step 1: Update compose.yaml to map unprivileged port 8110:80
student_exec \
  --step-name "Update compose.yaml to publish port 8110:80" \
  --cmd "cat <<'EOF' > \$HOME/rl-labs/ports/compose.yaml
services:
  web:
    image: nginx:alpine
    ports:
      - \"8110:80\"
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and verify http://localhost:8110/ responds
student_exec \
  --step-name "Start stack and verify port 8110" \
  --cmd "cd \$HOME/rl-labs/ports && docker compose up -d && sleep 2 && curl -fsS http://localhost:8110/ >/dev/null" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service 'web' published on unprivileged port 8110."
