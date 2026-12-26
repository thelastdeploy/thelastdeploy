#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Organizes Reusable Compose Fragments
# Module: docker-compose-files-and-overrides
# Section: 06-compose-configuration-reuse-and-extensions
# Lab ID: dkr-organize-reusable-compose-fragments
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-organize-reusable-compose-fragments"

# Step 1: Create compose.yaml defining svc-1 and svc-2 extending base.yaml
student_exec \
  --step-name "Create \$HOME/cmp-labs/fragments/compose.yaml extending base.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cmp-labs/fragments/compose.yaml\"
services:
  svc-1:
    extends:
      file: base.yaml
      service: base-svc
  svc-2:
    extends:
      file: base.yaml
      service: base-svc
EOF" \
  --expect-exit-code 0

# Step 2: Render resolved JSON to fragments_rendered.json
student_exec \
  --step-name "Render resolved JSON to \$HOME/cmp-labs/fragments_rendered.json" \
  --cmd "cd \"\$HOME/cmp-labs/fragments\" && docker compose config --format json > \"\$HOME/cmp-labs/fragments_rendered.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify rendered JSON
student_exec \
  --step-name "Verify svc-1 and svc-2 in fragments_rendered.json" \
  --cmd "jq -r '.services[\"svc-1\"].image, .services[\"svc-2\"].image' \"\$HOME/cmp-labs/fragments_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "alpine:3.18.5"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Reusable Compose fragments organized and rendered."

