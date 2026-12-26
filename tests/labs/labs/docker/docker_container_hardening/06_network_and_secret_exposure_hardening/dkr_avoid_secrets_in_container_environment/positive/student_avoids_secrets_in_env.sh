#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Avoids Secrets in Container Environment
# Module: docker-container-hardening
# Section: 06-network-and-secret-exposure-hardening
# Lab ID: dkr-avoid-secrets-in-container-environment
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-avoid-secrets-in-container-environment"

# Step 1: Recreate hrd-env-secret without -e API_TOKEN and with read-only secret mount
student_exec \
  --step-name "Recreate hrd-env-secret with /run/secrets/api_token:ro" \
  --cmd "docker rm -f hrd-env-secret && docker run -d --name hrd-env-secret -v \$HOME/hrd-labs/env-sec/api_token.txt:/run/secrets/api_token:ro alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify /run/secrets/api_token is readable
student_exec \
  --step-name "Verify /run/secrets/api_token contents" \
  --cmd "docker exec hrd-env-secret cat /run/secrets/api_token" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dummy-token-abc"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Secret removed from environment and mounted read-only at /run/secrets/api_token."

