#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Queries Docker Engine API
# Module: docker-engine-architecture
# Section: 04-docker-engine-api
# Lab ID: dkr-query-docker-engine-api
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-query-docker-engine-api"

# Step 1: Verify Unix socket exists
student_exec \
  --step-name "Check /var/run/docker.sock exists" \
  --cmd "ls -l /var/run/docker.sock" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker.sock"

# Step 2: Query /_ping over Unix socket and save response
student_exec \
  --step-name "Query /_ping endpoint via curl --unix-socket" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && curl -s --unix-socket /var/run/docker.sock http://localhost/_ping > \"\$HOME/docker-arch/api_ping.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify saved response
student_exec \
  --step-name "Verify api_ping.txt contains OK" \
  --cmd "cat \"\$HOME/docker-arch/api_ping.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "OK"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker Engine API /_ping response verified."
