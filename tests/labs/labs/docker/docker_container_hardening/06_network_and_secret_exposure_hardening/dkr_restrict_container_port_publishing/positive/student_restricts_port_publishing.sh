#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Container Port Publishing
# Module: docker-container-hardening
# Section: 06-network-and-secret-exposure-hardening
# Lab ID: dkr-restrict-container-port-publishing
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restrict-container-port-publishing"

# Step 1: Recreate hrd-port-app bound strictly to 127.0.0.1:8130:80
student_exec \
  --step-name "Recreate hrd-port-app bound to 127.0.0.1:8130:80" \
  --cmd "docker rm -f hrd-port-app && docker run -d --name hrd-port-app -p 127.0.0.1:8130:80 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify docker port hrd-port-app 80
student_exec \
  --step-name "Verify port binding is 127.0.0.1:8130" \
  --cmd "docker port hrd-port-app 80" \
  --expect-exit-code 0 \
  --expect-stdout-contains "127.0.0.1:8130"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container port publishing restricted to 127.0.0.1:8130."

