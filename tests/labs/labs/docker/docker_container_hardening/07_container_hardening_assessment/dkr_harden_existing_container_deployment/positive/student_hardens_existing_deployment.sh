#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Hardens Existing Container Deployment
# Module: docker-container-hardening
# Section: 07-container-hardening-assessment
# Lab ID: dkr-harden-existing-container-deployment
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-harden-existing-container-deployment"

# Step 1: Update compose.yaml to remove privileged: true and apply full hardening
student_exec \
  --step-name "Harden app service in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/hrd-labs/harden-compose/compose.yaml
services:
  app:
    image: alpine:3.18.5
    user: \"10001:10001\"
    read_only: true
    tmpfs:
      - \"/tmp:rw,noexec,nosuid\"
    cap_drop:
      - \"ALL\"
    security_opt:
      - \"no-new-privileges:true\"
    pids_limit: 64
    command: [\"sh\", \"-c\", \"sleep infinity\"]
EOF" \
  --expect-exit-code 0

# Step 2: Redeploy hardened Compose stack
student_exec \
  --step-name "Redeploy hardened Compose stack" \
  --cmd "cd \$HOME/hrd-labs/harden-compose && docker compose up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Existing Compose deployment hardened and verified."

