#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Migrates Data Between Compose Volumes
# Module: docker-compose-storage
# Section: 06-stateful-service-storage-workflows
# Lab ID: dkr-migrate-data-between-compose-volumes
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-migrate-data-between-compose-volumes"

# Step 1: Create cs-mig-new and copy data from cs-mig-old
student_exec \
  --step-name "Create cs-mig-new and copy data from cs-mig-old" \
  --cmd "docker volume create cs-mig-new && docker run --rm -v cs-mig-old:/from:ro -v cs-mig-new:/to alpine:3.18.5 sh -c 'cp -a /from/. /to/'" \
  --expect-exit-code 0

# Step 2: Update compose.yaml to mount external cs-mig-new and start project
student_exec \
  --step-name "Update \$HOME/cs-labs/migrate/compose.yaml to use cs-mig-new and start" \
  --cmd "cat <<'EOF' > \"\$HOME/cs-labs/migrate/compose.yaml\"
name: cs-mig

services:
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - cs-mig-new:/data

volumes:
  cs-mig-new:
    external: true
EOF
cd \"\$HOME/cs-labs/migrate\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify migrated ledger.dat inside app
student_exec \
  --step-name "Verify /data/ledger.dat inside app" \
  --cmd "cd \"\$HOME/cs-labs/migrate\" && docker compose exec -T app cat /data/ledger.dat" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tx-100"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Data migrated from cs-mig-old to cs-mig-new."

