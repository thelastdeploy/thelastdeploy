#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Local Development Database
# Module: docker-compose-development-workflows
# Section: 05-developer-tooling-and-workflows
# Lab ID: dkr-configure-local-development-database
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-local-development-database"

# Step 1: Update compose.yaml with named volume dev_db_data and DB_NAME/DB_USER env vars
student_exec \
  --step-name "Update \$HOME/cdw-labs/local-db/compose.yaml with volume and env vars" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/local-db/compose.yaml\"
services:
  dev-db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
    volumes:
      - dev_db_data:/var/lib/devdb
    environment:
      DB_NAME: app_dev
      DB_USER: devuser

volumes:
  dev_db_data: {}
EOF" \
  --expect-exit-code 0

# Step 2: Start stack, write seed.txt, and force-recreate dev-db
student_exec \
  --step-name "Start local-db, write seed.txt, and force-recreate dev-db" \
  --cmd "cd \"\$HOME/cdw-labs/local-db\" && docker compose up -d && docker compose exec -T dev-db sh -c 'mkdir -p /var/lib/devdb && echo \"seeded=true\" > /var/lib/devdb/seed.txt' && docker compose up -d --force-recreate dev-db" \
  --expect-exit-code 0

# Step 3: Verify seed.txt persisted after container recreation
student_exec \
  --step-name "Verify /var/lib/devdb/seed.txt persisted" \
  --cmd "cd \"\$HOME/cdw-labs/local-db\" && docker compose exec -T dev-db cat /var/lib/devdb/seed.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "seeded=true"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Local development database configured with named volume and persistent seed data."

