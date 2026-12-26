#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Healthcheck Failure and Recovery
# Module: docker-compose-dependencies-and-healthchecks
# Section: 05-restart-and-failure-behavior
# Lab ID: dkr-test-healthcheck-failure-and-recovery
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-healthcheck-failure-and-recovery"

# Step 1: Restore /tmp/healthy inside svc and wait for health status to become healthy
student_exec \
  --step-name "Restore /tmp/healthy inside svc and wait for healthy transition" \
  --cmd "docker compose -p cdh-hc-rec exec -T svc touch /tmp/healthy && SVC_ID=\$(docker compose -p cdh-hc-rec ps -q svc) && for i in 1 2 3 4 5 6; do ST=\$(docker inspect \"\$SVC_ID\" --format '{{.State.Health.Status}}'); [ \"\$ST\" = \"healthy\" ] && break; sleep 1; done && echo \"recovered_status=\$ST\" > \"\$HOME/cdh-labs/hc_recovery.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify hc_recovery.txt
student_exec \
  --step-name "Verify hc_recovery.txt contents" \
  --cmd "cat \"\$HOME/cdh-labs/hc_recovery.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "recovered_status=healthy"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Healthcheck failure and recovery verified."

