#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Volume Mount Options
# Module: docker-compose-storage
# Section: 05-storage-options-and-permissions
# Lab ID: dkr-configure-volume-mount-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-volume-mount-options"

# Step 1: Write compose.yaml with nocopy: true volume option
student_exec \
  --step-name "Create \$HOME/cs-labs/opts/compose.yaml with volume nocopy=true" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/opts/compose.yaml\"
name: cs-opts

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - type: volume
        source: opt-vol
        target: /opt/app
        volume:
          nocopy: true

volumes:
  opt-vol:
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cs-opts project" \
  --cmd "cd \"\$HOME/cs-labs/opts\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume mount option nocopy=true configured."

