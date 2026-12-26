#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Traces API Container Creation Request
# Module: docker-runtime-internals
# Section: 03-docker-engine-api-and-runtime-interaction
# Lab ID: dkr-trace-api-container-creation-request
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-trace-api-container-creation-request"

# Step 1: Create rti-api-ctr via POST /containers/create
student_exec \
  --step-name "Create rti-api-ctr via Engine REST API" \
  --cmd "curl -fsS --unix-socket /var/run/docker.sock -X POST -H 'Content-Type: application/json' -d '{\"Image\":\"alpine:3.18.5\",\"Cmd\":[\"sleep\",\"infinity\"]}' 'http://localhost/containers/create?name=rti-api-ctr' > \$HOME/rti-labs/api-create/create-resp.json" \
  --expect-exit-code 0

# Step 2: Start rti-api-ctr via POST /containers/rti-api-ctr/start
student_exec \
  --step-name "Start rti-api-ctr via Engine REST API" \
  --cmd "curl -fsS --unix-socket /var/run/docker.sock -X POST http://localhost/containers/rti-api-ctr/start" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container created and started directly via Docker Engine REST API."
