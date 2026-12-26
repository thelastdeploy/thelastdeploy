#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Migrates Legacy Compose File Format
# Module: docker-compose-files-and-overrides
# Section: 07-compose-configuration-maintenance
# Lab ID: dkr-migrate-legacy-compose-file-format
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-migrate-legacy-compose-file-format"

# Step 1: Migrate docker-compose.yml to modern compose.yaml with name: migrated-app
student_exec \
  --step-name "Migrate docker-compose.yml to compose.yaml without version:" \
  --cmd "rm -f \"\$HOME/cmp-labs/migrate/docker-compose.yml\" && cat <<'EOF' > \"\$HOME/cmp-labs/migrate/compose.yaml\"
name: migrated-app

services:
  web:
    image: nginx:alpine
EOF" \
  --expect-exit-code 0

# Step 2: Validate migrated compose.yaml quietly
student_exec \
  --step-name "Validate \$HOME/cmp-labs/migrate/compose.yaml with config --quiet" \
  --cmd "docker compose -f \"\$HOME/cmp-labs/migrate/compose.yaml\" config --quiet" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Legacy Compose file migrated to modern Compose Specification."

