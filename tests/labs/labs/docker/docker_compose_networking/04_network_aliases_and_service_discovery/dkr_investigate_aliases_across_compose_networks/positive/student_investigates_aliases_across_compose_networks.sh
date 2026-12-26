#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Aliases Across Compose Networks
# Module: docker-compose-networking
# Section: 04-network-aliases-and-service-discovery
# Lab ID: dkr-investigate-aliases-across-compose-networks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-aliases-across-compose-networks"

# Step 1: Test alias resolution from edge-client and record results
student_exec \
  --step-name "Test public-gw and internal-gw resolution from edge-client" \
  --cmd "{ if docker compose -p cn-ascope exec -T edge-client getent hosts public-gw >/dev/null 2>&1; then echo edge_resolves_public_gw=yes; else echo edge_resolves_public_gw=no; fi; if docker compose -p cn-ascope exec -T edge-client getent hosts internal-gw >/dev/null 2>&1; then echo edge_resolves_internal_gw=yes; else echo edge_resolves_internal_gw=no; fi; } > \"\$HOME/cn-labs/alias_scope.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify alias_scope.txt
student_exec \
  --step-name "Verify alias_scope.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/alias_scope.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "edge_resolves_public_gw=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Network-scoped Compose aliases verified."

