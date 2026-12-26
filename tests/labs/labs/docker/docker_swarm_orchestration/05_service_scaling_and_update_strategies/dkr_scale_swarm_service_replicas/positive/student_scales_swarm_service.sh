#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-scale-swarm-service-replicas"

student_exec --step-name "Scale Swarm service to 4 replicas" \
  --cmd 'docker service scale --detach=true sw-scale-svc=4 && printf "SERVICE=sw-scale-svc\nREPLICAS=4\n" > "$HOME/sw-labs/scale/scale.txt" && cat "$HOME/sw-labs/scale/scale.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=4"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service scaled to 4 replicas."

