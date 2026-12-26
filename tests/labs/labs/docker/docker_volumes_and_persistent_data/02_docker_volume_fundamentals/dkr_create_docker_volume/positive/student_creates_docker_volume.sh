#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Docker Volume
# Module: docker-volumes-and-persistent-data
# Section: 02-docker-volume-fundamentals
# Lab ID: dkr-create-docker-volume
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-docker-volume"

# Step 1: List existing volumes
student_exec \
  --step-name "List existing Docker volumes" \
  --cmd "docker volume ls" \
  --expect-exit-code 0

# Step 2: Create vol-app-data with label env=staging
student_exec \
  --step-name "Create vol-app-data with label env=staging" \
  --cmd "docker volume create --label env=staging vol-app-data" \
  --expect-exit-code 0

# Step 3: Self-verify volume and label
student_exec \
  --step-name "Inspect vol-app-data labels" \
  --cmd "docker volume inspect vol-app-data --format '{{json .Labels}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "staging"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume 'vol-app-data' created with label env=staging."

