#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Volume Subpath
# Module: docker-compose-storage
# Section: 05-storage-options-and-permissions
# Lab ID: dkr-configure-compose-volume-subpath
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-volume-subpath"

# Step 1: Write compose.yaml mounting subpath sub/data from external cs-subpath-vol
student_exec \
  --step-name "Create \$HOME/cs-labs/subpath/compose.yaml with subpath mount" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/subpath/compose.yaml\"
name: cs-subpath

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - type: volume
        source: cs-subpath-vol
        target: /app/data
        volume:
          subpath: sub/data

volumes:
  cs-subpath-vol:
    external: true
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify /app/data/hello.txt
student_exec \
  --step-name "Start cs-subpath and verify /app/data/hello.txt" \
  --cmd "cd \"\$HOME/cs-labs/subpath\" && docker compose up -d && docker compose exec -T app cat /app/data/hello.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "subpath-ok"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose volume subpath mounted."

