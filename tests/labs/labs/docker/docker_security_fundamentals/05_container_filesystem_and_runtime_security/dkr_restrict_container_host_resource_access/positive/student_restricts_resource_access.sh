#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Container Host Resource Access
# Module: docker-security-fundamentals
# Section: 05-container-filesystem-and-runtime-security
# Lab ID: dkr-restrict-container-host-resource-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restrict-container-host-resource-access"

# Step 1: Start sec-bounded with PID, memory, and CPU limits
student_exec \
  --step-name "Run sec-bounded with resource limits" \
  --cmd "docker run -d --name sec-bounded --pids-limit=64 --memory=64m --cpus=0.5 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect PidsLimit on sec-bounded
student_exec \
  --step-name "Verify PidsLimit on sec-bounded" \
  --cmd "docker inspect --format '{{.HostConfig.PidsLimit}}' sec-bounded" \
  --expect-exit-code 0 \
  --expect-stdout-contains "64"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'sec-bounded' running with PID, memory, and CPU limits."

