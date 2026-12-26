#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures User Namespace Remapping
# Module: docker-rootless-and-user-namespaces
# Section: 02-user-namespace-remapping
# Lab ID: dkr-configure-user-namespace-remapping
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-user-namespace-remapping"

# Step 1: Add userns-remap: dockremap to staged daemon.json and append subuid range
student_exec \
  --step-name "Configure staged daemon.json and subuid" \
  --cmd "jq '. + {\"userns-remap\": \"dockremap\"}' \$HOME/rl-labs/userns-cfg/daemon.json > \$HOME/rl-labs/userns-cfg/daemon.json.tmp && mv \$HOME/rl-labs/userns-cfg/daemon.json.tmp \$HOME/rl-labs/userns-cfg/daemon.json
echo 'dockremap:200000:65536' >> \$HOME/rl-labs/userns-cfg/subuid" \
  --expect-exit-code 0

# Step 2: Validate JSON syntax
student_exec \
  --step-name "Validate staged daemon.json with jq" \
  --cmd "jq -e '.[\"userns-remap\"] == \"dockremap\"' \$HOME/rl-labs/userns-cfg/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Staged userns-remap daemon.json and subuid configured."
