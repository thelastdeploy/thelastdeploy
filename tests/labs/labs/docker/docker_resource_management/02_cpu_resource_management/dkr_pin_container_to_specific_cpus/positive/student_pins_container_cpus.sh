#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pins Container to Specific CPUs
# Module: docker-resource-management
# Section: 02-cpu-resource-management
# Lab ID: dkr-pin-container-to-specific-cpus
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pin-container-to-specific-cpus"

# Step 1: Start res-cpu-pinned pinned to CPU 0
student_exec \
  --step-name "Run res-cpu-pinned with --cpuset-cpus=0" \
  --cmd "docker run -d --name res-cpu-pinned --cpuset-cpus=0 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect CpusetCpus
student_exec \
  --step-name "Verify CpusetCpus is 0" \
  --cmd "docker inspect --format '{{.HostConfig.CpusetCpus}}' res-cpu-pinned" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-cpu-pinned' pinned to CPU 0."

