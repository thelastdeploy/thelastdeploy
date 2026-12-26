#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Alias Resolution Across Networks
# Module: docker-dns-and-service-discovery
# Section: 03-container-names-and-network-aliases
# Lab ID: dkr-investigate-alias-resolution-across-networks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-alias-resolution-across-networks"

# Step 1: Test alias resolution from dns-front-client and record results
student_exec \
  --step-name "Test public-api and internal-api resolution from dns-front-client" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && { if docker exec dns-front-client getent hosts public-api >/dev/null 2>&1; then echo front_resolves_public=yes; else echo front_resolves_public=no; fi; if docker exec dns-front-client getent hosts internal-api >/dev/null 2>&1; then echo front_resolves_internal=yes; else echo front_resolves_internal=no; fi; } > \"\$HOME/dns-labs/alias_scope.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify alias_scope.txt
student_exec \
  --step-name "Verify alias_scope.txt contents" \
  --cmd "cat \"\$HOME/dns-labs/alias_scope.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "front_resolves_public=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Network-scoped alias isolation verified."

