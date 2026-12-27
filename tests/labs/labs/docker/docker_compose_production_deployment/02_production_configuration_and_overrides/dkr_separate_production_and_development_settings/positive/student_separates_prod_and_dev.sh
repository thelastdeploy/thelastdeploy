#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Separates Production and Development Settings
# Module: docker-compose-production-deployment
# Section: 02-production-configuration-and-overrides
# Lab ID: dkr-separate-production-and-development-settings
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-separate-production-and-development-settings"

# Step 1: Clean compose.yaml and move dev bind mount + debug port into compose.override.yaml
student_exec \
  --step-name "Separate dev settings into compose.override.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/sep-dev-prod/compose.yaml
services:
  app:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"sleep infinity\"]
EOF
cat <<'EOF' > \$HOME/cpd-labs/sep-dev-prod/compose.override.yaml
services:
  app:
    volumes:
      - ./dev-src:/app/dev-src
    ports:
      - \"9229:9229\"
EOF" \
  --expect-exit-code 0

# Step 2: Create compose.prod.yaml and start production stack
student_exec \
  --step-name "Create compose.prod.yaml and start production stack" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/sep-dev-prod/compose.prod.yaml
services:
  app:
    restart: unless-stopped
    environment:
      APP_ENV: production
EOF
cd \$HOME/cpd-labs/sep-dev-prod && docker compose -f compose.yaml -f compose.prod.yaml up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Development settings separated and production stack running cleanly."
