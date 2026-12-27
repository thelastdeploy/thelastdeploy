#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Rootless Docker Prerequisites
# Module: docker-rootless-and-user-namespaces
# Section: 03-rootless-docker-setup-and-configuration
# Lab ID: dkr-inspect-rootless-docker-prerequisites
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-rootless-docker-prerequisites"

# Step 1: Check newuidmap and /etc/subuid and record to prereq-report.txt
student_exec \
  --step-name "Check newuidmap and /etc/subuid prerequisites" \
  --cmd "if command -v newuidmap >/dev/null 2>&1; then echo 'newuidmap=present'; else echo 'newuidmap=missing'; fi > \$HOME/rl-labs/prereqs/prereq-report.txt
if [ -f /etc/subuid ]; then echo 'subuid=present'; else echo 'subuid=missing'; fi >> \$HOME/rl-labs/prereqs/prereq-report.txt" \
  --expect-exit-code 0

# Step 2: Verify prereq-report.txt contents
student_exec \
  --step-name "Verify prereq-report.txt contents" \
  --cmd "cat \$HOME/rl-labs/prereqs/prereq-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "newuidmap="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Rootless Docker host prerequisites checked."
