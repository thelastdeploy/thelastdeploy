#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Tmpfs Data Ephemerality
# Module: docker-bind-mounts-and-tmpfs
# Section: 03-tmpfs-mounts-and-ephemeral-storage
# Lab ID: dkr-verify-tmpfs-data-ephemerality
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-tmpfs-data-ephemerality"

# Step 1: Write token.txt inside /run/secrets tmpfs mount
student_exec \
  --step-name "Write token=abc to /run/secrets/token.txt inside bm-tmpfs-ephem" \
  --cmd "docker exec bm-tmpfs-ephem sh -c 'echo \"token=abc\" > /run/secrets/token.txt' && docker exec bm-tmpfs-ephem cat /run/secrets/token.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "token=abc"

# Step 2: Restart container and verify token.txt is wiped
student_exec \
  --step-name "Restart bm-tmpfs-ephem" \
  --cmd "docker restart bm-tmpfs-ephem" \
  --expect-exit-code 0

student_exec \
  --step-name "Confirm /run/secrets/token.txt no longer exists and record result" \
  --cmd "mkdir -p \"\$HOME/bm-labs\" && (! docker exec bm-tmpfs-ephem test -e /run/secrets/token.txt) && echo 'persisted_after_restart=no' > \"\$HOME/bm-labs/tmpfs_ephem.txt\"" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: tmpfs ephemerality across container restart verified."

