#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Network Configuration Errors
# Module: docker-compose-networking
# Section: 06-compose-networking-diagnostics
# Lab ID: dkr-investigate-compose-network-configuration-errors
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-network-configuration-errors"

# Step 1: Inspect validation error on diag-err/compose.yaml
student_exec \
  --step-name "Inspect validation error on \$HOME/cn-labs/diag-err/compose.yaml" \
  --cmd "docker compose -f \"\$HOME/cn-labs/diag-err/compose.yaml\" config 2>&1 || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-network"

# Step 2: Fix network name typo app-netwrok -> app-network and validate quietly
student_exec \
  --step-name "Fix typo in compose.yaml, validate, and start cn-diag-err" \
  --cmd "sed -i 's/app-netwrok/app-network/' \"\$HOME/cn-labs/diag-err/compose.yaml\" && cd \"\$HOME/cn-labs/diag-err\" && docker compose config --quiet && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose network configuration error fixed."

