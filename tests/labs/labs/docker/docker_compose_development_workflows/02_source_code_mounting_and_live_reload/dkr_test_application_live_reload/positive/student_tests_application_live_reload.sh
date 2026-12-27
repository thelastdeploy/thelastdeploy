#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Application Live Reload
# Module: docker-compose-development-workflows
# Section: 02-source-code-mounting-and-live-reload
# Lab ID: dkr-test-application-live-reload
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-application-live-reload"

# Step 1: Start cdw-reload, update index.html to reload-v2, and capture HTTP output
student_exec \
  --step-name "Start cdw-reload, update src/index.html, and save curl output to reload_out.txt" \
  --cmd "cd \"\$HOME/cdw-labs/reload\" && docker compose up -d && echo 'reload-v2' > \"\$HOME/cdw-labs/reload/src/index.html\" && sleep 2 && curl -sf --retry 5 --retry-delay 1 --retry-connrefused http://localhost:8098 > \"\$HOME/cdw-labs/reload_out.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify reload_out.txt
student_exec \
  --step-name "Verify reload_out.txt contents" \
  --cmd "cat \"\$HOME/cdw-labs/reload_out.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "reload-v2"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Application live reload verified."

