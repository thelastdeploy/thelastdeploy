#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Memory and Swap Limits
# Module: docker-resource-management
# Section: 03-memory-and-swap-management
# Lab ID: dkr-configure-container-memory-and-swap-limits
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-memory-and-swap-limits"

# Step 1: Start res-mem-swap with --memory=64m --memory-swap=128m
student_exec \
  --step-name "Run res-mem-swap with --memory=64m --memory-swap=128m" \
  --cmd "docker run -d --name res-mem-swap --memory=64m --memory-swap=128m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect Memory and MemorySwap
student_exec \
  --step-name "Verify Memory and MemorySwap values" \
  --cmd "docker inspect --format '{{.HostConfig.Memory}} {{.HostConfig.MemorySwap}}' res-mem-swap" \
  --expect-exit-code 0 \
  --expect-stdout-contains "134217728"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-mem-swap' configured with 64m RAM and 128m total RAM+swap."

