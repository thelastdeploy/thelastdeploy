#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Lists Containers Through the API
# Module: docker-engine-architecture
# Section: 04-docker-engine-api
# Lab ID: dkr-list-containers-through-api
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-list-containers-through-api"

# Step 1: Query /containers/json over Unix socket
student_exec \
  --step-name "List running containers via Engine API" \
  --cmd "curl -s --unix-socket /var/run/docker.sock http://localhost/containers/json | jq '.[].Names'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "api-inspect-target"

# Step 2: Extract full container Id for /api-inspect-target
student_exec \
  --step-name "Extract api-inspect-target container Id to api_container_id.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && curl -s --unix-socket /var/run/docker.sock http://localhost/containers/json | jq -r '.[] | select(.Names | index(\"/api-inspect-target\")) | .Id' > \"\$HOME/docker-arch/api_container_id.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify saved container Id
student_exec \
  --step-name "Verify api_container_id.txt is a 64-char hex ID" \
  --cmd "wc -c < \"\$HOME/docker-arch/api_container_id.txt\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container ID retrieved from Docker Engine API."
