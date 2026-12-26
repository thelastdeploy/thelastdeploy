#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Authenticates with Container Registry
# Module: docker-registry-and-image-distribution
# Section: 04-registry-authentication-and-access
# Lab ID: dkr-authenticate-with-container-registry
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-authenticate-with-container-registry"

# Step 1: Log in to authenticated registry on localhost:5001
student_exec \
  --step-name "Log in to localhost:5001 with docker login --password-stdin" \
  --cmd "echo 'tldpass123' | docker login localhost:5001 -u tlduser --password-stdin" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Login Succeeded"

# Step 2: Tag alpine:3.18.5 and push to localhost:5001
student_exec \
  --step-name "Tag and push localhost:5001/secure/alpine:1.0" \
  --cmd "docker tag alpine:3.18.5 localhost:5001/secure/alpine:1.0 && docker push localhost:5001/secure/alpine:1.0" \
  --expect-exit-code 0

# Step 3: Self-verify config.json and registry tags
student_exec \
  --step-name "Verify auth entry and pushed tag" \
  --cmd "jq '.auths | keys' \"\$HOME/.docker/config.json\" && curl -sf -u tlduser:tldpass123 http://localhost:5001/v2/secure/alpine/tags/list" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5001"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Authenticated with localhost:5001 and pushed image."

