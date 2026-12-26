#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Default Interpolation Values
# Module: docker-compose-environment-and-profiles
# Section: 01-compose-variable-interpolation
# Lab ID: dkr-configure-default-interpolation-values
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-default-interpolation-values"

# Step 1: Write compose.yaml with :- default interpolation syntax
student_exec \
  --step-name "Create \$HOME/ce-labs/defaults/compose.yaml with default values" \
  --cmd "mkdir -p \"\$HOME/ce-labs/defaults\" && cat <<'EOF' > \"\$HOME/ce-labs/defaults/compose.yaml\"
services:
  web:
    image: alpine:\${ALPINE_TAG:-3.18.5}
    ports:
      - \"\${HOST_PORT:-8093}:80\"
EOF" \
  --expect-exit-code 0

# Step 2: Render resolved JSON without setting ALPINE_TAG or HOST_PORT
student_exec \
  --step-name "Render defaults_rendered.json without env overrides" \
  --cmd "cd \"\$HOME/ce-labs/defaults\" && env -u ALPINE_TAG -u HOST_PORT docker compose config --format json > \"\$HOME/ce-labs/defaults_rendered.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify defaults in JSON
student_exec \
  --step-name "Verify default image and port in defaults_rendered.json" \
  --cmd "jq -r '.services.web.image, .services.web.ports[0].published' \"\$HOME/ce-labs/defaults_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8093"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Default interpolation values verified."

