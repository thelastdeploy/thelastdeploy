#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Secret Exposure Through Env Vars
# Module: docker-compose-environment-and-profiles
# Section: 06-configuration-safety-and-secret-handling
# Lab ID: dkr-identify-secret-exposure-through-environment-variables
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-secret-exposure-through-environment-variables"

# Step 1: Inspect running ce-leak app container .Config.Env and record audit
student_exec \
  --step-name "Inspect ce-leak app .Config.Env and write exposure_audit.txt" \
  --cmd "CID=\$(docker compose -p ce-leak ps -q app) && KEY=\$(docker inspect \"\$CID\" --format '{{range .Config.Env}}{{println .}}{{end}}' | grep 'leaked-pass-123' | cut -d'=' -f1) && printf 'visible_in_docker_inspect=yes\nexposed_key=%s\n' \"\$KEY\" > \"\$HOME/ce-labs/exposure_audit.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify exposure_audit.txt
student_exec \
  --step-name "Verify exposure_audit.txt contents" \
  --cmd "cat \"\$HOME/ce-labs/exposure_audit.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "exposed_key=DB_PASS"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Secret exposure via environment variables audited."

