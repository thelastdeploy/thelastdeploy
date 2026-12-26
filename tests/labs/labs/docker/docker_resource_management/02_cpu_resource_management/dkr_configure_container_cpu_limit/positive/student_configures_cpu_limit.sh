#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container CPU Limit
# Module: docker-resource-management
# Section: 02-cpu-resource-management
# Lab ID: dkr-configure-container-cpu-limit
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-cpu-limit"

# Step 1: Start res-cpu-limit with --cpus=0.5
student_exec \
  --step-name "Run res-cpu-limit with --cpus=0.5" \
  --cmd "docker run -d --name res-cpu-limit --cpus=0.5 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect NanoCpus
student_exec \
  --step-name "Verify NanoCpus is 500000000" \
  --cmd "docker inspect --format '{{.HostConfig.NanoCpus}}' res-cpu-limit" \
  --expect-exit-code 0 \
  --expect-stdout-contains "500000000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-cpu-limit' configured with --cpus=0.5."

