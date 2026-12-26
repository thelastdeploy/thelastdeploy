#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Compose Service Health Status
# Module: docker-compose-dependencies-and-healthchecks
# Section: 03-healthchecks-and-health-status
# Lab ID: dkr-inspect-compose-service-health-status
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-compose-service-health-status"

# Step 1: Inspect State.Health.Status and State.Health.FailingStreak and record them
student_exec \
  --step-name "Inspect app health status and failing streak and write health_inspect.txt" \
  --cmd "CID=\$(docker compose -p cdh-hc-insp ps -q app) && printf 'status=%s\nfailing_streak=%s\n' \"\$(docker inspect \"\$CID\" --format '{{.State.Health.Status}}')\" \"\$(docker inspect \"\$CID\" --format '{{.State.Health.FailingStreak}}')\" > \"\$HOME/cdh-labs/health_inspect.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify health_inspect.txt
student_exec \
  --step-name "Verify health_inspect.txt contents" \
  --cmd "cat \"\$HOME/cdh-labs/health_inspect.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=healthy"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service health status inspected."

