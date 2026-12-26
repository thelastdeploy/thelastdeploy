#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Overlay Network Availability
# Module: docker-custom-network-drivers
# Section: 06-network-driver-troubleshooting
# Lab ID: dkr-diagnose-overlay-network-availability
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-overlay-network-availability"

# Step 1: Check Swarm state and initialize Swarm
student_exec \
  --step-name "Initialize Swarm mode on 127.0.0.1" \
  --cmd "docker swarm init --advertise-addr 127.0.0.1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Swarm initialized"

# Step 2: Create attachable overlay network drv-fixed-overlay
student_exec \
  --step-name "Create attachable overlay network drv-fixed-overlay" \
  --cmd "docker network create -d overlay --attachable drv-fixed-overlay" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network availability diagnosed and created."

