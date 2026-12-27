#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Compose Configuration Errors
# Module: docker-compose-files-and-overrides
# Section: 03-compose-configuration-validation-and-rendering
# Lab ID: dkr-diagnose-compose-configuration-errors
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-compose-configuration-errors"

# Step 1: Inspect validation error on broken compose.yaml
student_exec \
  --step-name "Inspect validation error on broken compose.yaml" \
  --cmd "docker compose -f \"\$HOME/cmp-labs/broken/compose.yaml\" config 2>&1 || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "imag"

# Step 2: Fix typo 'imag:' -> 'image:' in compose.yaml
student_exec \
  --step-name "Fix invalid service property in \$HOME/cmp-labs/broken/compose.yaml" \
  --cmd "sed -i 's/imag:/image:/' \"\$HOME/cmp-labs/broken/compose.yaml\"" \
  --expect-exit-code 0

# Step 3: Verify config --quiet now succeeds
student_exec \
  --step-name "Verify docker compose config --quiet succeeds" \
  --cmd "docker compose -f \"\$HOME/cmp-labs/broken/compose.yaml\" config --quiet" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose configuration error diagnosed and fixed."

