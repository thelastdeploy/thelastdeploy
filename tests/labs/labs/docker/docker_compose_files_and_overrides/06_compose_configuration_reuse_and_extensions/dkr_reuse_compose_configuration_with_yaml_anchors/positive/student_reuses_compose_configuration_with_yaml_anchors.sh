#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reuses Compose Configuration With YAML Anchors
# Module: docker-compose-files-and-overrides
# Section: 06-compose-configuration-reuse-and-extensions
# Lab ID: dkr-reuse-compose-configuration-with-yaml-anchors
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reuse-compose-configuration-with-yaml-anchors"

# Step 1: Write compose.yaml with x-common-worker anchor and worker-a / worker-b services
student_exec \
  --step-name "Create \$HOME/cmp-labs/anchors/compose.yaml using YAML anchors" \
  --cmd "mkdir -p \"\$HOME/cmp-labs/anchors\" && cat <<'EOF' > \"\$HOME/cmp-labs/anchors/compose.yaml\"
x-common-worker: &common-worker
  image: alpine:3.18.5
  restart: unless-stopped
  command: [\"sleep\", \"1000\"]

services:
  worker-a:
    <<: *common-worker
  worker-b:
    <<: *common-worker
EOF" \
  --expect-exit-code 0

# Step 2: Validate with docker compose config --quiet
student_exec \
  --step-name "Validate compose.yaml with docker compose config --quiet" \
  --cmd "cd \"\$HOME/cmp-labs/anchors\" && docker compose config --quiet" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: YAML anchors and x-* extensions reused across services."

