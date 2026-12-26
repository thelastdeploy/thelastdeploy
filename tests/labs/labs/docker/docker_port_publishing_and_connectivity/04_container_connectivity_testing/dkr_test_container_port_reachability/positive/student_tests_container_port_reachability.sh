#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Container Port Reachability
# Module: docker-port-publishing-and-connectivity
# Section: 04-container-connectivity-testing
# Lab ID: dkr-test-container-port-reachability
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-container-port-reachability"

# Step 1: Test TCP reachability on 127.0.0.1:9000 and record result
student_exec \
  --step-name "Test TCP port 9000 reachability and record in tcp_check.txt" \
  --cmd "mkdir -p \"\$HOME/port-labs\" && if timeout 2 bash -c '</dev/tcp/127.0.0.1/9000' 2>/dev/null; then printf 'reachable=yes\nport=9000\n' > \"\$HOME/port-labs/tcp_check.txt\"; else printf 'reachable=no\nport=9000\n' > \"\$HOME/port-labs/tcp_check.txt\"; fi" \
  --expect-exit-code 0

# Step 2: Self-verify tcp_check.txt
student_exec \
  --step-name "Verify tcp_check.txt contents" \
  --cmd "cat \"\$HOME/port-labs/tcp_check.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "reachable=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container TCP port reachability verified."

