#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Bridge Network Connectivity
# Module: docker-bridge-networking
# Section: 04-bridge-network-addressing-and-troubleshooting
# Lab ID: dkr-diagnose-bridge-network-connectivity
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-bridge-network-connectivity"

# Step 1: Inspect br-web networks to see why it cannot reach br-db
student_exec \
  --step-name "Inspect br-web network attachments" \
  --cmd "docker inspect br-web --format '{{json .NetworkSettings.Networks}}'" \
  --expect-exit-code 0

# Step 2: Connect br-web to br-diag-net
student_exec \
  --step-name "Connect br-web to br-diag-net" \
  --cmd "docker network connect br-diag-net br-web" \
  --expect-exit-code 0

# Step 3: Verify TCP connectivity from br-web to br-db:5432
student_exec \
  --step-name "Verify br-web can reach br-db on port 5432" \
  --cmd "docker exec br-web nc -zv -w 2 br-db 5432" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bridge network connectivity diagnosed and restored."

