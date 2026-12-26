#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-remove-and-redeploy-swarm-services"

student_exec --step-name "Remove legacy service and redeploy with updated spec" \
  --cmd 'docker service rm sw-legacy-svc && docker service create --detach=true --name sw-legacy-svc --replicas 2 --env LEGACY=0 alpine:3.19 sleep 3600 && printf "REDEPLOYED=true\nREPLICAS=2\n" > "$HOME/sw-labs/redeploy/status.txt" && cat "$HOME/sw-labs/redeploy/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REDEPLOYED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service removed and redeployed."

