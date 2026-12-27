#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures AppArmor Container Profile
# Module: docker-container-hardening
# Section: 04-kernel-security-profiles
# Lab ID: dkr-configure-apparmor-container-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-apparmor-container-profile"

# Step 1: Check SecurityOptions for apparmor and apply profile or record unsupported
student_exec \
  --step-name "Check AppArmor support and configure container or status.txt" \
  --cmd "SECOPTS=\$(docker info --format '{{.SecurityOptions}}')
if [[ \"\$SECOPTS\" == *\"apparmor\"* ]]; then
  docker run -d --name hrd-aa-app --security-opt apparmor=docker-default alpine:3.18.5 sleep infinity
  echo 'apparmor=docker-default' > \$HOME/hrd-labs/apparmor/status.txt
else
  echo 'apparmor=unsupported' > \$HOME/hrd-labs/apparmor/status.txt
fi" \
  --expect-exit-code 0

# Step 2: Verify status.txt contents
student_exec \
  --step-name "Verify status.txt contents" \
  --cmd "cat \$HOME/hrd-labs/apparmor/status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "apparmor="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS:"

