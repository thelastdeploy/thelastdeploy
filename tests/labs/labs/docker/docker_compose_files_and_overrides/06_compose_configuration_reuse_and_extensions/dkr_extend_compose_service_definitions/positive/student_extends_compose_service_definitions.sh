#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Extends Compose Service Definitions
# Module: docker-compose-files-and-overrides
# Section: 06-compose-configuration-reuse-and-extensions
# Lab ID: dkr-extend-compose-service-definitions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-extend-compose-service-definitions"

# Step 1: Create compose.yaml extending base-service from common.yaml
student_exec \
  --step-name "Create \$HOME/cmp-labs/extends/compose.yaml extending common.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cmp-labs/extends/compose.yaml\"
services:
  app:
    extends:
      file: common.yaml
      service: base-service
    labels:
      app: billing
EOF" \
  --expect-exit-code 0

# Step 2: Verify merged config shows both labels
student_exec \
  --step-name "Verify merged labels via docker compose config" \
  --cmd "cd \"\$HOME/cmp-labs/extends\" && docker compose config" \
  --expect-exit-code 0 \
  --expect-stdout-contains "billing"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service extended from common.yaml."

