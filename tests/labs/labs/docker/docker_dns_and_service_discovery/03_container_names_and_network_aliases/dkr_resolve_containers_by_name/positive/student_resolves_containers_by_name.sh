#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Resolves Containers by Name
# Module: docker-dns-and-service-discovery
# Section: 03-container-names-and-network-aliases
# Lab ID: dkr-resolve-containers-by-name
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-resolve-containers-by-name"

# Step 1: Create dns-app-net bridge network
student_exec \
  --step-name "Create bridge network dns-app-net" \
  --cmd "docker network create dns-app-net" \
  --expect-exit-code 0

# Step 2: Run dns-redis and dns-worker on dns-app-net
student_exec \
  --step-name "Run dns-redis and dns-worker on dns-app-net" \
  --cmd "docker run -d --name dns-redis --network dns-app-net alpine:3.18.5 sh -c 'while true; do nc -l -p 6379; done' && docker run -d --name dns-worker --network dns-app-net alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Verify TCP connectivity from dns-worker to dns-redis:6379
student_exec \
  --step-name "Verify dns-worker can connect to dns-redis:6379" \
  --cmd "docker exec dns-worker nc -zv -w 2 dns-redis 6379" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container name resolution verified."

