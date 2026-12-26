#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Collects Container Inspection Data
# Module: docker-monitoring-and-observability
# Section: 02-docker-native-monitoring
# Lab ID: dkr-collect-container-inspection-data
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-collect-container-inspection-data"

# Step 1: Export .State JSON from obs-collect-demo to state.json
student_exec \
  --step-name "Export obs-collect-demo .State JSON to state.json" \
  --cmd "docker inspect --format '{{json .State}}' obs-collect-demo > \$HOME/obs-labs/collect/state.json" \
  --expect-exit-code 0

# Step 2: Verify state.json contents with jq
student_exec \
  --step-name "Verify state.json contents" \
  --cmd "jq -r '.Status' \$HOME/obs-labs/collect/state.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "running"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Structured container state JSON collected."

