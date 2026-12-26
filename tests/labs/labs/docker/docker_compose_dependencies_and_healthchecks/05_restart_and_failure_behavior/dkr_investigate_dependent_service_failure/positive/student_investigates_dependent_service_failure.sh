#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Dependent Service Failure
# Module: docker-compose-dependencies-and-healthchecks
# Section: 05-restart-and-failure-behavior
# Lab ID: dkr-investigate-dependent-service-failure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-dependent-service-failure"

# Step 1: Remove /tmp/db-ready inside db, wait for unhealthy, and inspect api restart count
student_exec \
  --step-name "Trigger db healthcheck failure and inspect db/api state" \
  --cmd "docker compose -p cdh-dep-fail exec -T db rm -f /tmp/db-ready && sleep 4 && DB_ID=\$(docker compose -p cdh-dep-fail ps -q db) && API_ID=\$(docker compose -p cdh-dep-fail ps -q api) && DB_H=\$(docker inspect \"\$DB_ID\" --format '{{.State.Health.Status}}') && API_RC=\$(docker inspect \"\$API_ID\" --format '{{.RestartCount}}') && { echo \"db_health=\$DB_H\"; if [ \"\$API_RC\" -gt 0 ]; then echo api_restarted_by_compose=yes; else echo api_restarted_by_compose=no; fi; } > \"\$HOME/cdh-labs/dep_failure.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify dep_failure.txt
student_exec \
  --step-name "Verify dep_failure.txt contents" \
  --cmd "cat \"\$HOME/cdh-labs/dep_failure.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "db_health=unhealthy"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dependent service runtime failure behavior verified."

