#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Cleans Up Compose Configuration Structure
# Module: docker-compose-files-and-overrides
# Section: 07-compose-configuration-maintenance
# Lab ID: dkr-clean-up-compose-configuration-structure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-clean-up-compose-configuration-structure"

# Step 1: Rewrite compose.yaml removing version: and extracting x-service-defaults anchor
student_exec \
  --step-name "Refactor \$HOME/cmp-labs/cleanup/compose.yaml with x-service-defaults anchor" \
  --cmd "cat <<'EOF' > \"\$HOME/cmp-labs/cleanup/compose.yaml\"
x-service-defaults: &service-defaults
  image: alpine:3.18.5
  restart: unless-stopped
  command: [\"sleep\", \"1000\"]

services:
  svc-a:
    <<: *service-defaults
  svc-b:
    <<: *service-defaults
EOF" \
  --expect-exit-code 0

# Step 2: Validate cleaned compose.yaml quietly
student_exec \
  --step-name "Validate cleaned compose.yaml with config --quiet" \
  --cmd "cd \"\$HOME/cmp-labs/cleanup\" && docker compose config --quiet" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose configuration cleaned up with x-service-defaults."

