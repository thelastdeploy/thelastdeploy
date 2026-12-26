#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Compose Configuration
# Module: docker-compose-files-and-overrides
# Section: 03-compose-configuration-validation-and-rendering
# Lab ID: dkr-validate-compose-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-compose-configuration"

# Step 1: Validate compose.yaml with --quiet
student_exec \
  --step-name "Validate \$HOME/cmp-labs/validate/compose.yaml with config --quiet" \
  --cmd "docker compose -f \"\$HOME/cmp-labs/validate/compose.yaml\" config --quiet" \
  --expect-exit-code 0

# Step 2: Extract sorted service names to services.txt
student_exec \
  --step-name "Save sorted service names to \$HOME/cmp-labs/services.txt" \
  --cmd "docker compose -f \"\$HOME/cmp-labs/validate/compose.yaml\" config --services | sort > \"\$HOME/cmp-labs/services.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify services.txt
student_exec \
  --step-name "Verify services.txt contents" \
  --cmd "cat \"\$HOME/cmp-labs/services.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "web"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose configuration validated and services listed."

