#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Volume Data Persistence
# Module: docker-volumes-and-persistent-data
# Section: 05-volume-troubleshooting-and-data-integrity
# Lab ID: dkr-verify-volume-data-persistence
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-volume-data-persistence"

# Step 1: Verify initial /data/checksum.txt inside vol-integrity-svc
student_exec \
  --step-name "Check /data/checksum.txt before container replacement" \
  --cmd "docker exec vol-integrity-svc cat /data/checksum.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v1-data"

# Step 2: Replace vol-integrity-svc and write /data/verify.txt
student_exec \
  --step-name "Remove and recreate vol-integrity-svc with vol-integrity" \
  --cmd "docker rm -f vol-integrity-svc && docker run -d --name vol-integrity-svc -v vol-integrity:/data alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

student_exec \
  --step-name "Write v2-verified to /data/verify.txt" \
  --cmd "docker exec vol-integrity-svc sh -c 'echo \"v2-verified\" > /data/verify.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify both files persist
student_exec \
  --step-name "Verify both checksum.txt and verify.txt" \
  --cmd "docker exec vol-integrity-svc sh -c 'cat /data/checksum.txt && cat /data/verify.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v1-data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume data integrity and persistence verified."

