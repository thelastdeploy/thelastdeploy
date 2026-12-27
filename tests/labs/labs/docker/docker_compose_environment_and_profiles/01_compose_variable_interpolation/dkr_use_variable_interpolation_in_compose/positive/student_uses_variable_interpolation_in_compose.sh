#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses Variable Interpolation in Compose
# Module: docker-compose-environment-and-profiles
# Section: 01-compose-variable-interpolation
# Lab ID: dkr-use-variable-interpolation-in-compose
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-variable-interpolation-in-compose"

# Step 1: Write compose.yaml using ${ALPINE_TAG} interpolation
student_exec \
  --step-name "Create \$HOME/ce-labs/interp/compose.yaml with \${ALPINE_TAG}" \
  --cmd "mkdir -p \"\$HOME/ce-labs/interp\" && cat <<'EOF' > \"\$HOME/ce-labs/interp/compose.yaml\"
services:
  web:
    image: alpine:\${ALPINE_TAG}
    command: [\"sleep\", \"1000\"]
EOF" \
  --expect-exit-code 0

# Step 2: Render resolved JSON with ALPINE_TAG=3.18.5
student_exec \
  --step-name "Render resolved JSON with ALPINE_TAG=3.18.5" \
  --cmd "cd \"\$HOME/ce-labs/interp\" && ALPINE_TAG=3.18.5 docker compose config --format json > \"\$HOME/ce-labs/interp_rendered.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify resolved image in JSON
student_exec \
  --step-name "Verify resolved image in interp_rendered.json" \
  --cmd "jq -r '.services.web.image' \"\$HOME/ce-labs/interp_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "alpine:3.18.5"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Variable interpolation verified."

