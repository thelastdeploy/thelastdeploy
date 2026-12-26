#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures CPU Shares and Weight
# Module: docker-resource-management
# Section: 02-cpu-resource-management
# Lab ID: dkr-configure-cpu-shares-and-weight
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-cpu-shares-and-weight"

# Step 1: Start res-cpu-high and res-cpu-low with relative --cpu-shares
student_exec \
  --step-name "Run res-cpu-high (2048) and res-cpu-low (512)" \
  --cmd "docker run -d --name res-cpu-high --cpu-shares=2048 alpine:3.18.5 sleep infinity && docker run -d --name res-cpu-low --cpu-shares=512 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect CpuShares on both containers
student_exec \
  --step-name "Verify CpuShares on res-cpu-high and res-cpu-low" \
  --cmd "docker inspect --format '{{.Name}}={{.HostConfig.CpuShares}}' res-cpu-high res-cpu-low" \
  --expect-exit-code 0 \
  --expect-stdout-contains "2048"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Relative CPU shares configured (2048 vs 512)."

