#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Rootless Networking Behavior
# Module: docker-rootless-and-user-namespaces
# Section: 04-rootless-networking-and-storage
# Lab ID: dkr-inspect-rootless-networking-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-rootless-networking-behavior"

# Step 1: Inspect default gateway inside rl-net-demo and record to gateway.txt
student_exec \
  --step-name "Record rl-net-demo default gateway to gateway.txt" \
  --cmd "docker exec rl-net-demo ip route | awk '/default/{print \$3}' > \$HOME/rl-labs/net-behavior/gateway.txt" \
  --expect-exit-code 0

# Step 2: Verify gateway.txt contents
student_exec \
  --step-name "Verify gateway.txt contents" \
  --cmd "cat \$HOME/rl-labs/net-behavior/gateway.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "."

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container default gateway inspected and recorded."
