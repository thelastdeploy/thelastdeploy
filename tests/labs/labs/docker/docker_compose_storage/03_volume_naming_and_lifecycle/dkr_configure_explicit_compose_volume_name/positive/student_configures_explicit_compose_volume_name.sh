#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Explicit Compose Volume Name
# Module: docker-compose-storage
# Section: 03-volume-naming-and-lifecycle
# Lab ID: dkr-configure-explicit-compose-volume-name
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-explicit-compose-volume-name"

# Step 1: Write compose.yaml with explicit volume name custom-app-storage
student_exec \
  --step-name "Create \$HOME/cs-labs/explicit/compose.yaml with explicit volume name" \
  --cmd "mkdir -p \"\$HOME/cs-labs/explicit\" && cat <<'EOF' > \"\$HOME/cs-labs/explicit/compose.yaml\"
name: cs-explicit

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - data:/data

volumes:
  data:
    name: custom-app-storage
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cs-explicit project" \
  --cmd "cd \"\$HOME/cs-labs/explicit\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Explicit Compose volume name configured."

