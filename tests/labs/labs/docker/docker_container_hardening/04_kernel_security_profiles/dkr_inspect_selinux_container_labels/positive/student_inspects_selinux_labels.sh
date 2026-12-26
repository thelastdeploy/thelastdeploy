#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects SELinux Container Labels
# Module: docker-container-hardening
# Section: 04-kernel-security-profiles
# Lab ID: dkr-inspect-selinux-container-labels
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-selinux-container-labels"

# Step 1: Check SecurityOptions for selinux and write selinux-status.txt
student_exec \
  --step-name "Inspect SELinux support and record selinux-status.txt" \
  --cmd "SECOPTS=\$(docker info --format '{{.SecurityOptions}}')
if [[ \"\$SECOPTS\" == *\"selinux\"* ]]; then
  echo 'selinux=enabled' > \$HOME/hrd-labs/selinux/selinux-status.txt
else
  echo 'selinux=disabled' > \$HOME/hrd-labs/selinux/selinux-status.txt
fi" \
  --expect-exit-code 0

# Step 2: Verify selinux-status.txt contents
student_exec \
  --step-name "Verify selinux-status.txt contents" \
  --cmd "cat \$HOME/hrd-labs/selinux/selinux-status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "selinux="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: SELinux support and container label status inspected."

