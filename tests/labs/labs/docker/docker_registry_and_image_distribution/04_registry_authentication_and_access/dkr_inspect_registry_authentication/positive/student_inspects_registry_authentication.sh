#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Registry Authentication
# Module: docker-registry-and-image-distribution
# Section: 04-registry-authentication-and-access
# Lab ID: dkr-inspect-registry-authentication
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-registry-authentication"

# Step 1: Inspect $HOME/.docker/config.json
student_exec \
  --step-name "Inspect authenticated registries in config.json" \
  --cmd "jq -r '.auths | keys[]' \"\$HOME/.docker/config.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5001"

# Step 2: Save authenticated registry host to auth_registry.txt
student_exec \
  --step-name "Save registry host to auth_registry.txt" \
  --cmd "mkdir -p \"\$HOME/reg-labs\" && jq -r '.auths | keys[0]' \"\$HOME/.docker/config.json\" > \"\$HOME/reg-labs/auth_registry.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify auth_registry.txt
student_exec \
  --step-name "Verify auth_registry.txt contents" \
  --cmd "cat \"\$HOME/reg-labs/auth_registry.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5001"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Registry authentication entry inspected."

