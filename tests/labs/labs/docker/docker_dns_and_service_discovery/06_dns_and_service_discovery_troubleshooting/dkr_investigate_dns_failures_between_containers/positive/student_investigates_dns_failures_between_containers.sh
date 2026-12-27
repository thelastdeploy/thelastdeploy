#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates DNS Failures Between Containers
# Module: docker-dns-and-service-discovery
# Section: 06-dns-and-service-discovery-troubleshooting
# Lab ID: dkr-investigate-dns-failures-between-containers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-dns-failures-between-containers"

# Step 1: Inspect dns-auth-svc aliases on dns-mismatch-net
student_exec \
  --step-name "Inspect aliases for dns-auth-svc" \
  --cmd "docker inspect dns-auth-svc --format '{{json .NetworkSettings.Networks}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "auth-v1"

# Step 2: Reconnect dns-auth-svc with alias auth-service
student_exec \
  --step-name "Reconnect dns-auth-svc to dns-mismatch-net with alias auth-service" \
  --cmd "docker network disconnect dns-mismatch-net dns-auth-svc && docker network connect --alias auth-service dns-mismatch-net dns-auth-svc" \
  --expect-exit-code 0

# Step 3: Verify dns-api-caller can reach http://auth-service
student_exec \
  --step-name "Verify dns-api-caller reaches http://auth-service" \
  --cmd "docker exec dns-api-caller wget -qO- http://auth-service" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Alias mismatch fixed and service reachable."

