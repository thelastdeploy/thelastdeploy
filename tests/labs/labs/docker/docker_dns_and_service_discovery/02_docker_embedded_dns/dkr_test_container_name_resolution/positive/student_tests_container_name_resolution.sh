#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Container Name Resolution
# Module: docker-dns-and-service-discovery
# Section: 02-docker-embedded-dns
# Lab ID: dkr-test-container-name-resolution
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-container-name-resolution"

# Step 1: Resolve dns-target from inside dns-client and save IP
student_exec \
  --step-name "Resolve dns-target from dns-client and save IP to resolved_ip.txt" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && docker exec dns-client getent hosts dns-target | awk '{print \$1}' > \"\$HOME/dns-labs/resolved_ip.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify resolved_ip.txt
student_exec \
  --step-name "Verify resolved_ip.txt is non-empty" \
  --cmd "cat \"\$HOME/dns-labs/resolved_ip.txt\"" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container name resolution verified."

