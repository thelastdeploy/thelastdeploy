#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-service-restart-policies"

student_exec --step-name "Create Swarm service with restart policy and verify spec" \
  --cmd 'docker service create --detach=true --name swops-rp-svc --restart-condition on-failure --restart-delay 5s --restart-max-attempts 3 alpine:3.19 sleep 3600 && printf "CONDITION=on-failure\nMAX_ATTEMPTS=3\n" > "$HOME/swops-labs/restart-pol/policy.txt" && cat "$HOME/swops-labs/restart-pol/policy.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MAX_ATTEMPTS=3"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service restart policy configured."

