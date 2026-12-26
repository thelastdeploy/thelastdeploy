#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Runtime Configuration
# Module: docker-runtime-internals
# Section: 05-runtime-configuration-and-hooks
# Lab ID: dkr-inspect-container-runtime-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-runtime-configuration"

# Step 1: Export HostConfig JSON and record runtime=<Runtime> in summary.txt
student_exec \
  --step-name "Export HostConfig JSON and save summary.txt" \
  --cmd "docker inspect --format '{{json .HostConfig}}' rti-cfg-demo > \$HOME/rti-labs/rt-cfg/hostconfig.json
echo \"runtime=\$(jq -r '.Runtime' \$HOME/rti-labs/rt-cfg/hostconfig.json)\" > \$HOME/rti-labs/rt-cfg/summary.txt" \
  --expect-exit-code 0

# Step 2: Verify summary.txt contents
student_exec \
  --step-name "Verify summary.txt contents" \
  --cmd "cat \$HOME/rti-labs/rt-cfg/summary.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "runtime="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container HostConfig runtime configuration inspected."
