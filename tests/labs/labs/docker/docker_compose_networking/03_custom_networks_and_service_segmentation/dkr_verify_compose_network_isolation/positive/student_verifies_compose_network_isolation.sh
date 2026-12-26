#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Compose Network Isolation
# Module: docker-compose-networking
# Section: 03-custom-networks-and-service-segmentation
# Lab ID: dkr-verify-compose-network-isolation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-compose-network-isolation"

# Step 1: Test connectivity from web to vault:8080 and record result
student_exec \
  --step-name "Test web to vault:8080 isolation and write isolation_check.txt" \
  --cmd "if docker compose -p cn-iso exec -T web nc -zv -w 2 vault 8080 >/dev/null 2>&1; then echo web_reaches_vault=yes > \"\$HOME/cn-labs/isolation_check.txt\"; else echo web_reaches_vault=no > \"\$HOME/cn-labs/isolation_check.txt\"; fi" \
  --expect-exit-code 0

# Step 2: Self-verify isolation_check.txt
student_exec \
  --step-name "Verify isolation_check.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/isolation_check.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "web_reaches_vault=no"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose network isolation verified."

