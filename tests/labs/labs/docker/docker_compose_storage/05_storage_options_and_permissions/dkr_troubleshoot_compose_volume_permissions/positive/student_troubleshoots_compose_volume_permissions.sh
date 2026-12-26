#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Troubleshoots Compose Volume Permissions
# Module: docker-compose-storage
# Section: 05-storage-options-and-permissions
# Lab ID: dkr-troubleshoot-compose-volume-permissions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-troubleshoot-compose-volume-permissions"

# Step 1: Fix /data ownership to 1000:1000 using one-off root run
student_exec \
  --step-name "Fix /data ownership to 1000:1000 via root run" \
  --cmd "cd \"\$HOME/cs-labs/perm\" && docker compose run --rm --user 0:0 app chown -R 1000:1000 /data" \
  --expect-exit-code 0

# Step 2: Write perm-fixed to /data/ok.txt as default UID 1000 user
student_exec \
  --step-name "Write perm-fixed to /data/ok.txt as UID 1000" \
  --cmd "cd \"\$HOME/cs-labs/perm\" && docker compose exec -T app sh -c 'echo perm-fixed > /data/ok.txt'" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose volume permissions fixed for UID 1000."

