#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Shares Named Volume Between Compose Services
# Module: docker-compose-storage
# Section: 02-named-volumes-in-compose
# Lab ID: dkr-share-named-volume-between-compose-services
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-share-named-volume-between-compose-services"

# Step 1: Write compose.yaml with shared-logs rw for writer and ro for reader
student_exec \
  --step-name "Create \$HOME/cs-labs/share/compose.yaml sharing shared-logs" \
  --cmd "mkdir -p \"\$HOME/cs-labs/share\" && cat <<'EOF' > \"\$HOME/cs-labs/share/compose.yaml\"
name: cs-share

services:
  writer:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - shared-logs:/logs
  reader:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - type: volume
        source: shared-logs
        target: /logs
        read_only: true

volumes:
  shared-logs:
EOF" \
  --expect-exit-code 0

# Step 2: Start project and write log-ok from writer
student_exec \
  --step-name "Start cs-share and write /logs/app.log from writer" \
  --cmd "cd \"\$HOME/cs-labs/share\" && docker compose up -d && docker compose exec -T writer sh -c 'echo log-ok > /logs/app.log'" \
  --expect-exit-code 0

# Step 3: Verify reader can read /logs/app.log
student_exec \
  --step-name "Verify reader reads /logs/app.log" \
  --cmd "cd \"\$HOME/cs-labs/share\" && docker compose exec -T reader cat /logs/app.log" \
  --expect-exit-code 0 \
  --expect-stdout-contains "log-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Shared named volume configured with read-write and read-only access."

