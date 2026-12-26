#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Engine API Version
# Module: docker-engine-architecture
# Section: 04-docker-engine-api
# Lab ID: dkr-inspect-engine-api-version
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-engine-api-version"

# Step 1: Query /version endpoint via Unix socket
student_exec \
  --step-name "Query /version endpoint over docker.sock" \
  --cmd "curl -s --unix-socket /var/run/docker.sock http://localhost/version | jq '{ApiVersion, MinAPIVersion}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ApiVersion"

# Step 2: Write ApiVersion and MinAPIVersion to api_versions.txt
student_exec \
  --step-name "Save ApiVersion and MinAPIVersion to api_versions.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && curl -s --unix-socket /var/run/docker.sock http://localhost/version | jq -r '\"ApiVersion=\" + .ApiVersion + \"\nMinAPIVersion=\" + .MinAPIVersion' > \"\$HOME/docker-arch/api_versions.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify api_versions.txt
student_exec \
  --step-name "Verify api_versions.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/api_versions.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "MinAPIVersion="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Engine API version and MinAPIVersion verified."
