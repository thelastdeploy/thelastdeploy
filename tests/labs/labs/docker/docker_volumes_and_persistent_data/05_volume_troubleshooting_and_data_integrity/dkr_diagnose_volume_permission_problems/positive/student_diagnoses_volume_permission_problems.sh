#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Volume Permission Problems
# Module: docker-volumes-and-persistent-data
# Section: 05-volume-troubleshooting-and-data-integrity
# Lab ID: dkr-diagnose-volume-permission-problems
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-volume-permission-problems"

# Step 1: Inspect /data ownership inside vol-perm-app
student_exec \
  --step-name "Inspect /data ownership and user inside vol-perm-app" \
  --cmd "docker exec vol-perm-app ls -ld /data" \
  --expect-exit-code 0 \
  --expect-stdout-contains "root"

# Step 2: Fix ownership to 1000:1000 using temporary root container
student_exec \
  --step-name "Fix /data ownership to 1000:1000" \
  --cmd "docker run --rm -v vol-perm-data:/data alpine:3.18.5 chown -R 1000:1000 /data" \
  --expect-exit-code 0

# Step 3: Write /data/probe.txt as UID 1000 inside vol-perm-app and verify
student_exec \
  --step-name "Write /data/probe.txt from vol-perm-app" \
  --cmd "docker exec vol-perm-app sh -c 'echo \"ok\" > /data/probe.txt' && docker exec vol-perm-app cat /data/probe.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume ownership fixed for non-root UID 1000."

