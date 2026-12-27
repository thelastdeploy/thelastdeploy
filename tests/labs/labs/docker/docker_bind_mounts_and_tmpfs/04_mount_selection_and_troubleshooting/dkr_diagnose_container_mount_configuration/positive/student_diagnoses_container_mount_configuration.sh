#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Container Mount Configuration
# Module: docker-bind-mounts-and-tmpfs
# Section: 04-mount-selection-and-troubleshooting
# Lab ID: dkr-diagnose-container-mount-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-container-mount-configuration"

# Step 1: Inspect bm-diag-app Mounts and HostConfig.Tmpfs
student_exec \
  --step-name "Inspect bm-diag-app Mounts and Tmpfs" \
  --cmd "docker inspect bm-diag-app --format '{{json .Mounts}}' && docker inspect bm-diag-app --format '{{json .HostConfig.Tmpfs}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/tmp/ephem"

# Step 2: Record mount types in diag_mounts.txt
student_exec \
  --step-name "Save mount types to diag_mounts.txt" \
  --cmd "printf 'data=volume\nhost=bind\nephem=tmpfs\n' > \"\$HOME/bm-labs/diag_mounts.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify diag_mounts.txt
student_exec \
  --step-name "Verify diag_mounts.txt contents" \
  --cmd "cat \"\$HOME/bm-labs/diag_mounts.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ephem=tmpfs"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container mount configuration diagnosed accurately."

