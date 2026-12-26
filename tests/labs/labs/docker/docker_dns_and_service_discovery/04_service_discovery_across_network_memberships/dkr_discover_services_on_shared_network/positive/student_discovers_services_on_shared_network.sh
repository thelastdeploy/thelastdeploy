#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Discovers Services on Shared Network
# Module: docker-dns-and-service-discovery
# Section: 04-service-discovery-across-network-memberships
# Lab ID: dkr-discover-services-on-shared-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-discover-services-on-shared-network"

# Step 1: Start dns-cache on dns-shared-net with alias cache
student_exec \
  --step-name "Run dns-cache on dns-shared-net with alias cache" \
  --cmd "docker run -d --name dns-cache --network dns-shared-net --network-alias cache alpine:3.18.5 sh -c 'while true; do nc -l -p 11211; done'" \
  --expect-exit-code 0

# Step 2: Verify dns-app can reach both dns-db:5432 and cache:11211
student_exec \
  --step-name "Verify dns-app can connect to dns-db:5432 and cache:11211" \
  --cmd "docker exec dns-app nc -zv -w 2 dns-db 5432 && docker exec dns-app nc -zv -w 2 cache 11211" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Services discovered on shared network."

