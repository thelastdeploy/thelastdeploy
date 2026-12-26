#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Unset Compose Variables
# Module: docker-compose-environment-and-profiles
# Section: 01-compose-variable-interpolation
# Lab ID: dkr-investigate-unset-compose-variables
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-unset-compose-variables"

# Step 1: Test unset required var and unset optional var, then record findings
student_exec \
  --step-name "Test unset variable behavior and write unset_report.txt" \
  --cmd "cd \"\$HOME/ce-labs/unset\" && { if env -u MUST_SET -u UNSET_VAR docker compose config >/dev/null 2>&1; then echo required_syntax_fails_when_unset=no; else echo required_syntax_fails_when_unset=yes; fi; OPT=\$(MUST_SET=ok env -u UNSET_VAR docker compose config --format json | jq -r '.services.app.environment.OPTIONAL_VAL'); if [ -z \"\$OPT\" ]; then echo optional_unset_empty=yes; else echo optional_unset_empty=no; fi; } > \"\$HOME/ce-labs/unset_report.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify unset_report.txt
student_exec \
  --step-name "Verify unset_report.txt contents" \
  --cmd "cat \"\$HOME/ce-labs/unset_report.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "required_syntax_fails_when_unset=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unset variable behavior investigated."

