#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Connects Containers Through Bridge Network
# Module: docker-bridge-networking
# Section: 03-container-communication-on-bridge-networks
# Lab ID: dkr-connect-containers-through-bridge-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-connect-containers-through-bridge-network"

# Step 1: Create bridge network br-mesh
student_exec \
  --step-name "Create bridge network br-mesh" \
  --cmd "docker network create br-mesh" \
  --expect-exit-code 0

# Step 2: Run br-api and br-client on br-mesh
student_exec \
  --step-name "Run br-api and br-client attached to br-mesh" \
  --cmd "docker run -d --name br-api --network br-mesh nginx:alpine && docker run -d --name br-client --network br-mesh alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Verify HTTP connectivity from br-client to br-api
student_exec \
  --step-name "Verify br-client can reach http://br-api" \
  --cmd "docker exec br-client wget -qO- http://br-api" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Containers connected and communicating over 'br-mesh'."

