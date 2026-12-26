#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Startup Order
# Module: docker-compose-dependencies-and-healthchecks
# Section: 02-depends-on-and-startup-order
# Lab ID: dkr-investigate-compose-startup-order
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-startup-order"

# Step 1: Start cdh-order and inspect app logs
student_exec \
  --step-name "Start cdh-order and inspect app logs" \
  --cmd "cd \"\$HOME/cdh-labs/order\" && docker compose up -d && sleep 1 && docker compose logs app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "DB_NOT_READY"

# Step 2: Record observation to startup_order.txt
student_exec \
  --step-name "Record startup order finding in \$HOME/cdh-labs/startup_order.txt" \
  --cmd "cd \"\$HOME/cdh-labs/order\" && if docker compose logs app | grep -q 'DB_WAS_READY'; then echo short_depends_on_waits_for_ready=yes; else echo short_depends_on_waits_for_ready=no; fi > \"\$HOME/cdh-labs/startup_order.txt\"" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Startup order vs readiness distinction verified."

