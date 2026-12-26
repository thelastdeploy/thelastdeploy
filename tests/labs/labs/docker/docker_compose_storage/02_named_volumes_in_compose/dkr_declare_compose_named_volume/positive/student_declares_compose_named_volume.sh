#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Declares Compose Named Volume
# Module: docker-compose-storage
# Section: 02-named-volumes-in-compose
# Lab ID: dkr-declare-compose-named-volume
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-declare-compose-named-volume"

# Step 1: Write compose.yaml declaring app-data named volume
student_exec \
  --step-name "Create \$HOME/cs-labs/declare/compose.yaml with app-data volume" \
  --cmd "mkdir -p \"\$HOME/cs-labs/declare\" && cat <<'EOF' > \"\$HOME/cs-labs/declare/compose.yaml\"
name: cs-declare

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - app-data:/var/lib/app

volumes:
  app-data: {}
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cs-declare project" \
  --cmd "cd \"\$HOME/cs-labs/declare\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Named volume declared and mounted in Compose."

