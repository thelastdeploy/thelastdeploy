#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Reusable Compose Development Workflow
# Module: docker-compose-development-workflows
# Section: 06-development-workflow-integration
# Lab ID: dkr-build-reusable-compose-development-workflow
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-reusable-compose-development-workflow"

# Step 1: Update compose.yaml with store_data named volume and create compose.override.yaml for web
student_exec \
  --step-name "Configure compose.yaml and compose.override.yaml in \$HOME/cdw-labs/reusable-dev" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/reusable-dev/compose.yaml\"
services:
  web:
    image: nginx:alpine
  store:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
    volumes:
      - store_data:/data

volumes:
  store_data: {}
EOF
cat <<'EOF' > \"\$HOME/cdw-labs/reusable-dev/compose.override.yaml\"
services:
  web:
    volumes:
      - ./src:/usr/share/nginx/html
    ports:
      - \"8096:80\"
    environment:
      APP_ENV: development
EOF" \
  --expect-exit-code 0

# Step 2: Start full stack in detached mode
student_exec \
  --step-name "Start reusable-dev stack with docker compose up -d" \
  --cmd "cd \"\$HOME/cdw-labs/reusable-dev\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify HTTP response and APP_ENV inside web
student_exec \
  --step-name "Verify http://localhost:8096/ and APP_ENV inside web" \
  --cmd "cd \"\$HOME/cdw-labs/reusable-dev\" && curl -fsS http://localhost:8096/ && docker compose exec -T web printenv APP_ENV" \
  --expect-exit-code 0 \
  --expect-stdout-contains "development"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Reusable Compose development workflow is up and verified."
