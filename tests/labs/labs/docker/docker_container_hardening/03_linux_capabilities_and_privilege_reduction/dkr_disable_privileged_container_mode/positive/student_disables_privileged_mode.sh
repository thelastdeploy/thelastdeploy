#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Disables Privileged Container Mode
# Module: docker-container-hardening
# Section: 03-linux-capabilities-and-privilege-reduction
# Lab ID: dkr-disable-privileged-container-mode
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-disable-privileged-container-mode"

# Step 1: Recreate hrd-unpriv-fix without --privileged and with --cap-drop=ALL
student_exec \
  --step-name "Recreate hrd-unpriv-fix without --privileged" \
  --cmd "docker rm -f hrd-unpriv-fix && docker run -d --name hrd-unpriv-fix --cap-drop=ALL --security-opt no-new-privileges:true alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify Privileged=false
student_exec \
  --step-name "Verify Privileged is false on hrd-unpriv-fix" \
  --cmd "docker inspect --format '{{.HostConfig.Privileged}}' hrd-unpriv-fix" \
  --expect-exit-code 0 \
  --expect-stdout-contains "false"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Privileged mode disabled and capabilities dropped on 'hrd-unpriv-fix'."

