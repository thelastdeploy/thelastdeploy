#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses External Compose Volume
# Module: docker-compose-storage
# Section: 03-volume-naming-and-lifecycle
# Lab ID: dkr-use-external-compose-volume
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-external-compose-volume"

# Step 1: Write compose.yaml referencing external ext-shared-vol
student_exec \
  --step-name "Create \$HOME/cs-labs/ext/compose.yaml with external ext-shared-vol" \
  --cmd "mkdir -p \"\$HOME/cs-labs/ext\" && cat <<'EOF' > \"\$HOME/cs-labs/ext/compose.yaml\"
name: cs-ext

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - ext-shared-vol:/data

volumes:
  ext-shared-vol:
    external: true
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify /data/seed.txt
student_exec \
  --step-name "Start cs-ext and verify /data/seed.txt" \
  --cmd "cd \"\$HOME/cs-labs/ext\" && docker compose up -d && docker compose exec -T app cat /data/seed.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "external-seed"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: External Compose volume attached and data verified."

