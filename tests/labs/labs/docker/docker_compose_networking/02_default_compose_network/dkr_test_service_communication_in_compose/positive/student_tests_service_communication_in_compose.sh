#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Service Communication in Compose
# Module: docker-compose-networking
# Section: 02-default-compose-network
# Lab ID: dkr-test-service-communication-in-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-service-communication-in-compose"

# Step 1: Start cn-comm in detached mode
student_exec \
  --step-name "Start cn-comm Compose project" \
  --cmd "cd \"\$HOME/cn-labs/comm\" && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Test HTTP communication from client to web and record status
student_exec \
  --step-name "Verify client reaches http://web and record comm_check.txt" \
  --cmd "cd \"\$HOME/cn-labs/comm\" && if docker compose exec -T client wget -qO- http://web >/dev/null 2>&1; then echo status=reachable > \"\$HOME/cn-labs/comm_check.txt\"; else echo status=unreachable > \"\$HOME/cn-labs/comm_check.txt\"; fi" \
  --expect-exit-code 0

# Step 3: Self-verify comm_check.txt
student_exec \
  --step-name "Verify comm_check.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/comm_check.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=reachable"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service-to-service communication verified."

