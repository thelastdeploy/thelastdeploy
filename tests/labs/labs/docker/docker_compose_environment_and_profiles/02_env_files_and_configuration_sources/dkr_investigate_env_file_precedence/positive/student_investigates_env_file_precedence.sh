#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Env File Precedence
# Module: docker-compose-environment-and-profiles
# Section: 02-env-files-and-configuration-sources
# Lab ID: dkr-investigate-env-file-precedence
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-env-file-precedence"

# Step 1: Render with MODE=from_shell and compare against .env value
student_exec \
  --step-name "Test shell env precedence over .env and write prec_report.txt" \
  --cmd "cd \"\$HOME/ce-labs/prec\" && VAL=\$(MODE=from_shell docker compose config --format json | jq -r '.services.app.environment.MODE') && { if [ \"\$VAL\" = \"from_shell\" ]; then echo shell_overrides_dotenv=yes; else echo shell_overrides_dotenv=no; fi; echo \"resolved_mode=\$VAL\"; } > \"\$HOME/ce-labs/prec_report.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify prec_report.txt
student_exec \
  --step-name "Verify prec_report.txt contents" \
  --cmd "cat \"\$HOME/ce-labs/prec_report.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "resolved_mode=from_shell"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Env file precedence verified."

