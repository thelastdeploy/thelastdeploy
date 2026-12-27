#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Resolves Compose Services by Name
# Module: docker-compose-networking
# Section: 04-network-aliases-and-service-discovery
# Lab ID: dkr-resolve-compose-services-by-name
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-resolve-compose-services-by-name"

# Step 1: Start cn-resolve in detached mode
student_exec \
  --step-name "Start cn-resolve Compose project" \
  --cmd "cd \"\$HOME/cn-labs/resolve\" && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Test DNS resolution and TCP port 6379 from app to cache
student_exec \
  --step-name "Test cache resolution and port 6379 reachability and write resolve_check.txt" \
  --cmd "cd \"\$HOME/cn-labs/resolve\" && { if docker compose exec -T app getent hosts cache >/dev/null 2>&1; then echo service_name_resolved=yes; else echo service_name_resolved=no; fi; if docker compose exec -T app nc -zv -w 2 cache 6379 >/dev/null 2>&1; then echo port_6379_reachable=yes; else echo port_6379_reachable=no; fi; } > \"\$HOME/cn-labs/resolve_check.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify resolve_check.txt
student_exec \
  --step-name "Verify resolve_check.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/resolve_check.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "port_6379_reachable=yes"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service name resolution verified."

