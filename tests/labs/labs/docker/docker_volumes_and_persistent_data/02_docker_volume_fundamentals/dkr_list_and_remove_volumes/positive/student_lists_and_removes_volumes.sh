#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Lists and Removes Volumes
# Module: docker-volumes-and-persistent-data
# Section: 02-docker-volume-fundamentals
# Lab ID: dkr-list-and-remove-volumes
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-list-and-remove-volumes"

# Step 1: List volumes and check attached container
student_exec \
  --step-name "List Docker volumes" \
  --cmd "docker volume ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-old-1"

# Step 2: Remove unused volumes vol-old-1 and vol-old-2
student_exec \
  --step-name "Remove unused volumes vol-old-1 and vol-old-2" \
  --cmd "docker volume rm vol-old-1 vol-old-2" \
  --expect-exit-code 0

# Step 3: Self-verify vol-keep-me remains
student_exec \
  --step-name "Verify vol-keep-me is preserved" \
  --cmd "docker volume ls --format '{{.Name}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-keep-me"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unused volumes removed while active volume preserved."

