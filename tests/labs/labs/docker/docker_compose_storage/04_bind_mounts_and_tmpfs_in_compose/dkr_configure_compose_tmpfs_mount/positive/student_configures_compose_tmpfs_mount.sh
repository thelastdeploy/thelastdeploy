#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Tmpfs Mount
# Module: docker-compose-storage
# Section: 04-bind-mounts-and-tmpfs-in-compose
# Lab ID: dkr-configure-compose-tmpfs-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-tmpfs-mount"

# Step 1: Write compose.yaml with 32 MiB tmpfs mount at /tmp/ram
student_exec \
  --step-name "Create \$HOME/cs-labs/tmpfs/compose.yaml with 32 MiB tmpfs mount" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/tmpfs/compose.yaml\"
name: cs-tmpfs

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - type: tmpfs
        target: /tmp/ram
        tmpfs:
          size: 33554432
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify tmpfs mount size
student_exec \
  --step-name "Start cs-tmpfs and verify /tmp/ram mount" \
  --cmd "cd \"\$HOME/cs-labs/tmpfs\" && docker compose up -d && docker compose exec -T app df -Pm /tmp/ram" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tmpfs"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose tmpfs mount configured with 32 MiB size."

