#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Volume Mount Issues
# Module: docker-volumes-and-persistent-data
# Section: 05-volume-troubleshooting-and-data-integrity
# Lab ID: dkr-investigate-volume-mount-issues
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-volume-mount-issues"

# Step 1: Inspect vol-ro-broken mounts and observe RW=false
student_exec \
  --step-name "Inspect vol-ro-broken Mounts" \
  --cmd "docker inspect vol-ro-broken --format '{{json .Mounts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains '"RW":false'

# Step 2: Recreate vol-ro-broken read-write and write /data/status.txt
student_exec \
  --step-name "Remove and recreate vol-ro-broken with read-write mount" \
  --cmd "docker rm -f vol-ro-broken && docker run -d --name vol-ro-broken -v vol-ro-target:/data alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

student_exec \
  --step-name "Write fixed to /data/status.txt" \
  --cmd "docker exec vol-ro-broken sh -c 'echo \"fixed\" > /data/status.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify /data/status.txt
student_exec \
  --step-name "Verify /data/status.txt inside vol-ro-broken" \
  --cmd "docker exec vol-ro-broken cat /data/status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "fixed"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Read-only mount issue fixed and verified."

