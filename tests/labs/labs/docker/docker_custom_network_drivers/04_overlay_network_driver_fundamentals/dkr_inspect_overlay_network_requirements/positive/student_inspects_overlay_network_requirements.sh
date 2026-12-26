#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Overlay Network Requirements
# Module: docker-custom-network-drivers
# Section: 04-overlay-network-driver-fundamentals
# Lab ID: dkr-inspect-overlay-network-requirements
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-overlay-network-requirements"

# Step 1: Check Swarm state and test overlay creation failure before Swarm init
student_exec \
  --step-name "Check Swarm state and test overlay creation requirement" \
  --cmd "mkdir -p \"\$HOME/drv-labs\" && STATE=\$(docker info --format '{{.Swarm.LocalNodeState}}') && { echo \"local_state=\$STATE\"; if docker network create -d overlay test-ovl >/dev/null 2>&1; then docker network rm test-ovl >/dev/null 2>&1 || true; echo swarm_required=no; else echo swarm_required=yes; fi; } > \"\$HOME/drv-labs/overlay_req.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify overlay_req.txt
student_exec \
  --step-name "Verify overlay_req.txt contents" \
  --cmd "cat \"\$HOME/drv-labs/overlay_req.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "local_state=inactive"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network Swarm requirement verified."

