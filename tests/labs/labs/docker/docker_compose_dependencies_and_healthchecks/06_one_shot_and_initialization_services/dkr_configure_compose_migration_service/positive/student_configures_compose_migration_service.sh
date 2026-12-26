#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Compose Migration Service
# Module: docker-compose-dependencies-and-healthchecks
# Section: 06-one-shot-and-initialization-services
# Lab ID: dkr-configure-compose-migration-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-compose-migration-service"

# Step 1: Write compose.yaml chaining db -> migrator -> app
student_exec \
  --step-name "Create \$HOME/cdh-labs/migrate/compose.yaml with db -> migrator -> app chain" \
  --cmd "cat <<'EOF' > \"\$HOME/cdh-labs/migrate/compose.yaml\"
name: cdh-migrate

services:
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"touch /tmp/ok && sleep 1000\"]
    healthcheck:
      test: [\"CMD\", \"test\", \"-f\", \"/tmp/ok\"]
      interval: 1s
      retries: 5
  migrator:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"echo v2 > /data/schema.txt\"]
    volumes:
      - mig-data:/data
    depends_on:
      db:
        condition: service_healthy
  app:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    volumes:
      - mig-data:/data
    depends_on:
      migrator:
        condition: service_completed_successfully

volumes:
  mig-data:
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdh-migrate project" \
  --cmd "cd \"\$HOME/cdh-labs/migrate\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify /data/schema.txt inside app
student_exec \
  --step-name "Verify /data/schema.txt inside app" \
  --cmd "cd \"\$HOME/cdh-labs/migrate\" && docker compose exec -T app cat /data/schema.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Migration chain db -> migrator -> app verified."

