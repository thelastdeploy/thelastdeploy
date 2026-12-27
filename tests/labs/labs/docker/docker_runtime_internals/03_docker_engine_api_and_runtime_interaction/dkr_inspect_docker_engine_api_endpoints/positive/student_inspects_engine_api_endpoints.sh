#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Engine API Endpoints
# Module: docker-runtime-internals
# Section: 03-docker-engine-api-and-runtime-interaction
# Lab ID: dkr-inspect-docker-engine-api-endpoints
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-engine-api-endpoints"

# Step 1: Ping Docker Engine API over /var/run/docker.sock
student_exec \
  --step-name "Ping Docker Engine /_ping endpoint" \
  --cmd "curl -fsS --unix-socket /var/run/docker.sock http://localhost/_ping" \
  --expect-exit-code 0 \
  --expect-stdout-contains "OK"

# Step 2: Query /containers/json and save to containers.json
student_exec \
  --step-name "Query /containers/json over Unix socket" \
  --cmd "curl -fsS --unix-socket /var/run/docker.sock http://localhost/containers/json > \$HOME/rti-labs/api-endpoints/containers.json" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker Engine API /containers/json queried directly."
