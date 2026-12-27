#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Renders Resolved Compose Configuration
# Module: docker-compose-files-and-overrides
# Section: 03-compose-configuration-validation-and-rendering
# Lab ID: dkr-render-resolved-compose-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-render-resolved-compose-configuration"

# Step 1: Render merged Compose configuration from $HOME/cmp-labs/render
student_exec \
  --step-name "Render merged Compose configuration to \$HOME/cmp-labs/rendered.yaml" \
  --cmd "cd \"\$HOME/cmp-labs/render\" && docker compose config > \"\$HOME/cmp-labs/rendered.yaml\"" \
  --expect-exit-code 0

# Step 2: Self-verify rendered.yaml contains merged restart policy
student_exec \
  --step-name "Verify rendered.yaml contains merged restart policy" \
  --cmd "cat \"\$HOME/cmp-labs/rendered.yaml\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "unless-stopped"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Resolved Compose configuration rendered accurately."

