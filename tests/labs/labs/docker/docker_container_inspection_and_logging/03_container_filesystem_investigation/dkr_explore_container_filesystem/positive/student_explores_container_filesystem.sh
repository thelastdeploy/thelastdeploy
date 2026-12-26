#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Explores Container Filesystem
# Module: docker-container-inspection-and-logging
# Section: 03-container-filesystem-investigation
# Lab ID: dkr-explore-container-filesystem
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-explore-container-filesystem"

# Step 1: Inspect writable layer changes with docker diff
student_exec \
  --step-name "Run docker diff on insp-fs-app" \
  --cmd "docker diff insp-fs-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-created.conf"

# Step 2: Save docker diff output to fs_diff.txt
student_exec \
  --step-name "Save docker diff output to fs_diff.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker diff insp-fs-app > \"\$HOME/insp-labs/fs_diff.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify fs_diff.txt
student_exec \
  --step-name "Verify fs_diff.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/fs_diff.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.log"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container filesystem diff captured."

