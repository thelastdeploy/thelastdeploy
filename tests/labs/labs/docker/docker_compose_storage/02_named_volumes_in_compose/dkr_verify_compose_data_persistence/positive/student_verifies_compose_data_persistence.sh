#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Compose Data Persistence
# Module: docker-compose-storage
# Section: 02-named-volumes-in-compose
# Lab ID: dkr-verify-compose-data-persistence
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-compose-data-persistence"

# Step 1: Run docker compose down (preserving volumes) and up -d
student_exec \
  --step-name "Run docker compose down and up -d in \$HOME/cs-labs/persist" \
  --cmd "cd \"\$HOME/cs-labs/persist\" && docker compose down && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Verify persisted-row-1 is still present in /data/rows.txt
student_exec \
  --step-name "Verify /data/rows.txt persisted across down/up" \
  --cmd "cd \"\$HOME/cs-labs/persist\" && docker compose exec -T db cat /data/rows.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "persisted-row-1"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose volume data persisted across down/up."

