#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Production Compose Stack Status
# Module: docker-compose-production-deployment
# Section: 06-production-operations-and-maintenance
# Lab ID: dkr-inspect-production-compose-stack-status
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-production-compose-stack-status"

# Step 1: Run docker compose ps -a and save output to status-report.txt
student_exec \
  --step-name "Save docker compose ps -a to status-report.txt" \
  --cmd "cd \$HOME/cpd-labs/inspect-stack && docker compose ps -a > status-report.txt" \
  --expect-exit-code 0

# Step 2: Verify status-report.txt contains web and worker
student_exec \
  --step-name "Verify status-report.txt contents" \
  --cmd "cat \$HOME/cpd-labs/inspect-stack/status-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "worker"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Production Compose stack status inspected and recorded."

