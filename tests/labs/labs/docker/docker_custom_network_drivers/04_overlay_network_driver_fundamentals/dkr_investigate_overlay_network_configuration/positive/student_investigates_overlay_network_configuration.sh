#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Overlay Network Configuration
# Module: docker-custom-network-drivers
# Section: 04-overlay-network-driver-fundamentals
# Lab ID: dkr-investigate-overlay-network-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-overlay-network-configuration"

# Step 1: Inspect drv-overlay-cfg and record configuration to overlay_cfg.txt
student_exec \
  --step-name "Inspect drv-overlay-cfg and write overlay_cfg.txt" \
  --cmd "mkdir -p \"\$HOME/drv-labs\" && printf 'driver=%s\nscope=%s\nattachable=%s\nsubnet=%s\n' \"\$(docker network inspect drv-overlay-cfg --format '{{.Driver}}')\" \"\$(docker network inspect drv-overlay-cfg --format '{{.Scope}}')\" \"\$(docker network inspect drv-overlay-cfg --format '{{.Attachable}}')\" \"\$(docker network inspect drv-overlay-cfg --format '{{(index .IPAM.Config 0).Subnet}}')\" > \"\$HOME/drv-labs/overlay_cfg.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify overlay_cfg.txt
student_exec \
  --step-name "Verify overlay_cfg.txt contents" \
  --cmd "cat \"\$HOME/drv-labs/overlay_cfg.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "scope=swarm"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network configuration inspected."

