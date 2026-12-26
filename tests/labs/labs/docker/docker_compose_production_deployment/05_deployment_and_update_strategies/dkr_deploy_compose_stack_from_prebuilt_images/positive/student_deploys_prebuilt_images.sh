#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Deploys Compose Stack from Prebuilt Images
# Module: docker-compose-production-deployment
# Section: 05-deployment-and-update-strategies
# Lab ID: dkr-deploy-compose-stack-from-prebuilt-images
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-deploy-compose-stack-from-prebuilt-images"

# Step 1: Replace build directive with prebuilt-web:1.0.0 image in compose.yaml
student_exec \
  --step-name "Update compose.yaml to use prebuilt-web:1.0.0" \
  --cmd "cat <<'EOF' > \$HOME/cpd-labs/prebuilt-deploy/compose.yaml
services:
  web:
    image: prebuilt-web:1.0.0
    ports:
      - \"8104:80\"
EOF" \
  --expect-exit-code 0

# Step 2: Deploy with --no-build and verify http://localhost:8104/
student_exec \
  --step-name "Deploy with --no-build and verify response" \
  --cmd "cd \$HOME/cpd-labs/prebuilt-deploy && docker compose up -d --no-build && sleep 2 && curl -fsS http://localhost:8104/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "prebuilt-v1.0.0"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Stack deployed from prebuilt image without building."

