#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Service Network Membership
# Module: docker-compose-networking
# Section: 02-default-compose-network
# Lab ID: dkr-investigate-compose-service-network-membership
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-service-network-membership"

# Step 1: Inspect api and worker NetworkSettings.Networks and record shared network
student_exec \
  --step-name "Inspect api and worker network membership and write membership.txt" \
  --cmd "API_NET=\$(docker inspect \"\$(docker compose -p cn-member ps -q api)\" --format '{{range \$k, \$v := .NetworkSettings.Networks}}{{\$k}}{{end}}') && WRK_NET=\$(docker inspect \"\$(docker compose -p cn-member ps -q worker)\" --format '{{range \$k, \$v := .NetworkSettings.Networks}}{{\$k}}{{end}}') && { echo \"shared_network=\$API_NET\"; if [ \"\$API_NET\" = \"\$WRK_NET\" ]; then echo both_attached=yes; else echo both_attached=no; fi; } > \"\$HOME/cn-labs/membership.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify membership.txt
student_exec \
  --step-name "Verify membership.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/membership.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "shared_network=cn-member_default"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service network membership verified."

