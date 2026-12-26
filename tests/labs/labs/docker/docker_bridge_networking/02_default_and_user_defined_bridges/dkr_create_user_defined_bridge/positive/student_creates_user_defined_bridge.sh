#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates User-Defined Bridge
# Module: docker-bridge-networking
# Section: 02-default-and-user-defined-bridges
# Lab ID: dkr-create-user-defined-bridge
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-user-defined-bridge"

# Step 1: Create user-defined bridge network with label tier=app
student_exec \
  --step-name "Create bridge network br-app-net with label tier=app" \
  --cmd "docker network create --driver bridge --label tier=app br-app-net" \
  --expect-exit-code 0

# Step 2: Inspect created network
student_exec \
  --step-name "Verify br-app-net driver and label" \
  --cmd "docker network inspect br-app-net --format '{{.Driver}} {{index .Labels \"tier\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "bridge app"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: User-defined bridge 'br-app-net' created."

