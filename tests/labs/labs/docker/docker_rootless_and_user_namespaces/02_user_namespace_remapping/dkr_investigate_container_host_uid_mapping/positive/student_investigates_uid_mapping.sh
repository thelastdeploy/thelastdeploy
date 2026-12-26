#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container-to-Host UID Mapping
# Module: docker-rootless-and-user-namespaces
# Section: 02-user-namespace-remapping
# Lab ID: dkr-investigate-container-host-uid-mapping
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-host-uid-mapping"

# Step 1: Inspect uid_map.sample
student_exec \
  --step-name "Inspect uid_map.sample" \
  --cmd "cat \$HOME/rl-labs/uid-map/uid_map.sample" \
  --expect-exit-code 0 \
  --expect-stdout-contains "165536"

# Step 2: Compute mapped host UIDs for container UID 0 and 1000
student_exec \
  --step-name "Write mapped host UIDs to mapped-uids.txt" \
  --cmd "printf 'container_0=165536\ncontainer_1000=166536\n' > \$HOME/rl-labs/uid-map/mapped-uids.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container-to-host UID mapping calculated accurately."
