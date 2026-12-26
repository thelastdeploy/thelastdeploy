#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reviews Container Security Boundaries
# Module: docker-container-hardening
# Section: 05-container-isolation-and-host-protection
# Lab ID: dkr-review-container-security-boundaries
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-review-container-security-boundaries"

# Step 1: Inspect PidMode and NetworkMode on hrd-bnd-a and hrd-bnd-b
student_exec \
  --step-name "Inspect PidMode and NetworkMode on containers" \
  --cmd "docker inspect --format '{{.Name}} pid={{.HostConfig.PidMode}} net={{.HostConfig.NetworkMode}}' hrd-bnd-a hrd-bnd-b" \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid=host"

# Step 2: Record violating container name in violation.txt
student_exec \
  --step-name "Write hrd-bnd-b to violation.txt" \
  --cmd "echo 'hrd-bnd-b' > \$HOME/hrd-labs/boundaries/violation.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host isolation boundary violation identified."

