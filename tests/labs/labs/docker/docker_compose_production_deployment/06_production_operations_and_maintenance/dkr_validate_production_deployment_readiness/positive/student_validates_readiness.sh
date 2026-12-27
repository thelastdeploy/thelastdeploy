#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Production Deployment Readiness
# Module: docker-compose-production-deployment
# Section: 06-production-operations-and-maintenance
# Lab ID: dkr-validate-production-deployment-readiness
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-production-deployment-readiness"

# Step 1: Declare missing_prod_net in compose.prod.yaml
student_exec \
  --step-name "Fix missing_prod_net declaration in compose.prod.yaml" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/readiness/compose.prod.yaml
services:
  app:
    restart: always
    networks:
      - missing_prod_net

networks:
  missing_prod_net: {}
EOF" \
  --expect-exit-code 0

# Step 2: Run config -q and write READY to readiness.txt
student_exec \
  --step-name "Validate config -q and write readiness.txt" \
  --cmd "cd \$HOME/cpd-labs/readiness && docker compose -f compose.yaml -f compose.prod.yaml config -q && echo 'READY' > readiness.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production Compose configuration validated and marked READY."

