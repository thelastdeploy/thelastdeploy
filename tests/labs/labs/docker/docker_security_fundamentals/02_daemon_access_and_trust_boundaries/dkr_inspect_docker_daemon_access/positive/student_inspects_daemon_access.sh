#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Daemon Access
# Module: docker-security-fundamentals
# Section: 02-daemon-access-and-trust-boundaries
# Lab ID: dkr-inspect-docker-daemon-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-daemon-access"

# Step 1: Inspect docker info SecurityOptions and save to daemon-report.txt
student_exec \
  --step-name "Save docker info SecurityOptions to daemon-report.txt" \
  --cmd "docker info --format '{{.SecurityOptions}}' > \$HOME/sec-labs/daemon-access/daemon-report.txt" \
  --expect-exit-code 0

# Step 2: Verify daemon-report.txt is non-empty
student_exec \
  --step-name "Verify daemon-report.txt contents" \
  --cmd "cat \$HOME/sec-labs/daemon-access/daemon-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "seccomp"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker daemon security options inspected and recorded."

