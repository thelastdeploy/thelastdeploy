#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Memory Limit
# Module: docker-resource-management
# Section: 03-memory-and-swap-management
# Lab ID: dkr-configure-container-memory-limit
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-memory-limit"

# Step 1: Start res-mem-limit with --memory=64m
student_exec \
  --step-name "Run res-mem-limit with --memory=64m" \
  --cmd "docker run -d --name res-mem-limit --memory=64m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify HostConfig.Memory is 67108864
student_exec \
  --step-name "Verify HostConfig.Memory is 67108864" \
  --cmd "docker inspect --format '{{.HostConfig.Memory}}' res-mem-limit" \
  --expect-exit-code 0 \
  --expect-stdout-contains "67108864"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-mem-limit' configured with --memory=64m."

