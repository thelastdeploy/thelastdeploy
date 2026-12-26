#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Bridge Container Isolation
# Module: docker-bridge-networking
# Section: 03-container-communication-on-bridge-networks
# Lab ID: dkr-investigate-bridge-container-isolation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-bridge-container-isolation"

# Step 1: Test cross-bridge connectivity and record result
student_exec \
  --step-name "Test cross-bridge ping from br-svc-a to br-svc-b and record result" \
  --cmd "mkdir -p \"\$HOME/br-labs\" && if docker exec br-svc-a ping -c 1 -W 1 br-svc-b >/dev/null 2>&1; then echo cross_bridge_reachable=yes > \"\$HOME/br-labs/isolation.txt\"; else echo cross_bridge_reachable=no > \"\$HOME/br-labs/isolation.txt\"; fi" \
  --expect-exit-code 0

# Step 2: Self-verify isolation.txt
student_exec \
  --step-name "Verify isolation.txt contents" \
  --cmd "cat \"\$HOME/br-labs/isolation.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cross_bridge_reachable=no"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cross-bridge isolation verified."

