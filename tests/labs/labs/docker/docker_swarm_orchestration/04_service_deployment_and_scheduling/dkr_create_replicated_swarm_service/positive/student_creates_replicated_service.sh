#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-replicated-swarm-service"

student_exec --step-name "Create replicated Swarm service with 3 replicas" \
  --cmd 'docker service create --detach=true --name sw-web --replicas 3 alpine:3.19 sleep 3600 && printf "SERVICE=sw-web\nREPLICAS=3\n" > "$HOME/sw-labs/replicated/service.txt" && cat "$HOME/sw-labs/replicated/service.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=3"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Replicated Swarm service created."

