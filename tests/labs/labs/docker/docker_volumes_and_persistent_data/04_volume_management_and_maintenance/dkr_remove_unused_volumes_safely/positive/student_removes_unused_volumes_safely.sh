#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Removes Unused Volumes Safely
# Module: docker-volumes-and-persistent-data
# Section: 04-volume-management-and-maintenance
# Lab ID: dkr-remove-unused-volumes-safely
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-remove-unused-volumes-safely"

# Step 1: List dangling volumes
student_exec \
  --step-name "List dangling Docker volumes" \
  --cmd "docker volume ls -f dangling=true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-dangling-a"

# Step 2: Remove unused dangling volumes
student_exec \
  --step-name "Remove vol-dangling-a and vol-dangling-b" \
  --cmd "docker volume rm vol-dangling-a vol-dangling-b" \
  --expect-exit-code 0

# Step 3: Self-verify vol-active-data remains
student_exec \
  --step-name "Verify vol-active-data is still present" \
  --cmd "docker volume ls --format '{{.Name}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-active-data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unused dangling volumes safely removed."

