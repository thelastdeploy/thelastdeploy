#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Volume into Container
# Module: docker-volumes-and-persistent-data
# Section: 03-mounting-volumes-into-containers
# Lab ID: dkr-mount-volume-into-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-volume-into-container"

# Step 1: Create volume vol-web-data
student_exec \
  --step-name "Create vol-web-data volume" \
  --cmd "docker volume create vol-web-data" \
  --expect-exit-code 0

# Step 2: Run vol-web-app with vol-web-data mounted at /var/lib/app
student_exec \
  --step-name "Start vol-web-app with mounted volume" \
  --cmd "docker run -d --name vol-web-app --mount type=volume,source=vol-web-data,target=/var/lib/app alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify mount on vol-web-app
student_exec \
  --step-name "Inspect Mounts on vol-web-app" \
  --cmd "docker inspect vol-web-app --format '{{json .Mounts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-web-data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume 'vol-web-data' mounted into 'vol-web-app'."

