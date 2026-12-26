#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Overlay Network
# Module: docker-custom-network-drivers
# Section: 04-overlay-network-driver-fundamentals
# Lab ID: dkr-create-overlay-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-overlay-network"

# Step 1: Initialize Swarm on 127.0.0.1
student_exec \
  --step-name "Initialize Docker Swarm with advertise-addr 127.0.0.1" \
  --cmd "docker swarm init --advertise-addr 127.0.0.1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Swarm initialized"

# Step 2: Create attachable overlay network drv-overlay-net
student_exec \
  --step-name "Create attachable overlay network drv-overlay-net" \
  --cmd "docker network create -d overlay --attachable drv-overlay-net" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Attachable overlay network created."

