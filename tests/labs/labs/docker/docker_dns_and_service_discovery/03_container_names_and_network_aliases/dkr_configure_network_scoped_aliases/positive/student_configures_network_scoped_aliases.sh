#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Network-Scoped Aliases
# Module: docker-dns-and-service-discovery
# Section: 03-container-names-and-network-aliases
# Lab ID: dkr-configure-network-scoped-aliases
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-network-scoped-aliases"

# Step 1: Run dns-backend-1 with network-alias api-service on dns-alias-net
student_exec \
  --step-name "Run dns-backend-1 on dns-alias-net with alias api-service" \
  --cmd "docker run -d --name dns-backend-1 --network dns-alias-net --network-alias api-service nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify dns-caller can reach http://api-service
student_exec \
  --step-name "Verify dns-caller reaches http://api-service" \
  --cmd "docker exec dns-caller wget -qO- http://api-service" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Network-scoped alias 'api-service' configured and reachable."

