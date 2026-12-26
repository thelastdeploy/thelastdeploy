#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects AppArmor Container Profile
# Module: docker-security-fundamentals
# Section: 04-security-profiles-and-isolation
# Lab ID: dkr-inspect-apparmor-container-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-apparmor-container-profile"

# Step 1: Inspect AppArmorProfile of sec-aa-demo and save to apparmor-status.txt
student_exec \
  --step-name "Save AppArmorProfile of sec-aa-demo" \
  --cmd "docker inspect --format 'apparmor={{.AppArmorProfile}}' sec-aa-demo > \$HOME/sec-labs/apparmor/apparmor-status.txt" \
  --expect-exit-code 0

# Step 2: Verify apparmor-status.txt contents
student_exec \
  --step-name "Verify apparmor-status.txt contents" \
  --cmd "cat \$HOME/sec-labs/apparmor/apparmor-status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "apparmor="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container AppArmor profile inspected and recorded."

