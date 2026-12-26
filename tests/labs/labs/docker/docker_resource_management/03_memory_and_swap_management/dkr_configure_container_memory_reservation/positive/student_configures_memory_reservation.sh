#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Memory Reservation
# Module: docker-resource-management
# Section: 03-memory-and-swap-management
# Lab ID: dkr-configure-container-memory-reservation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-memory-reservation"

# Step 1: Start res-mem-reserve with --memory=128m --memory-reservation=64m
student_exec \
  --step-name "Run res-mem-reserve with memory reservation" \
  --cmd "docker run -d --name res-mem-reserve --memory=128m --memory-reservation=64m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect Memory and MemoryReservation
student_exec \
  --step-name "Verify Memory and MemoryReservation values" \
  --cmd "docker inspect --format '{{.HostConfig.Memory}} {{.HostConfig.MemoryReservation}}' res-mem-reserve" \
  --expect-exit-code 0 \
  --expect-stdout-contains "67108864"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-mem-reserve' configured with soft reservation 64m and hard limit 128m."

