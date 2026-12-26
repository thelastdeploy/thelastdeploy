#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Database Persistence
# Module: docker-compose-storage
# Section: 06-stateful-service-storage-workflows
# Lab ID: dkr-configure-compose-database-persistence
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-database-persistence"

# Step 1: Write compose.yaml declaring pg-data mounted at /var/lib/postgresql/data
student_exec \
  --step-name "Create \$HOME/cs-labs/db/compose.yaml with pg-data volume" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/db/compose.yaml\"
name: cs-db

services:
  db:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - pg-data:/var/lib/postgresql/data

volumes:
  pg-data:
EOF" \
  --expect-exit-code 0

# Step 2: Start project, write version.txt, and force-recreate db
student_exec \
  --step-name "Start cs-db, write version.txt, and force-recreate db" \
  --cmd "cd \"\$HOME/cs-labs/db\" && docker compose up -d && docker compose exec -T db sh -c 'echo schema_v1 > /var/lib/postgresql/data/version.txt' && docker compose up -d --force-recreate" \
  --expect-exit-code 0

# Step 3: Verify version.txt persisted across container recreation
student_exec \
  --step-name "Verify version.txt persisted after force-recreate" \
  --cmd "cd \"\$HOME/cs-labs/db\" && docker compose exec -T db cat /var/lib/postgresql/data/version.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "schema_v1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose database persistence verified."

