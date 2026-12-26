#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits User Namespace Isolation
# Module: docker-rootless-and-user-namespaces
# Section: 06-rootless-security-validation
# Lab ID: dkr-audit-user-namespace-isolation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-user-namespace-isolation"

# Step 1: Inspect Config.User and HostConfig.UsernsMode on rl-audit-ctr
student_exec \
  --step-name "Inspect rl-audit-ctr user and userns mode" \
  --cmd "docker inspect --format 'user={{.Config.User}} userns={{.HostConfig.UsernsMode}}' rl-audit-ctr > \$HOME/rl-labs/audit-userns/isolation-audit.txt" \
  --expect-exit-code 0

# Step 2: Verify isolation-audit.txt contents
student_exec \
  --step-name "Verify isolation-audit.txt contents" \
  --cmd "cat \$HOME/rl-labs/audit-userns/isolation-audit.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "user=1000:1000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container user and userns mode audited."

