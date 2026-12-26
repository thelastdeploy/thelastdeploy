#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-deploy-global-swarm-service"

student_exec --step-name "Deploy global Swarm service" \
  --cmd 'docker service create --detach=true --name sw-agent --mode global alpine:3.19 sleep 3600 && printf "SERVICE=sw-agent\nMODE=global\n" > "$HOME/sw-labs/global/service.txt" && cat "$HOME/sw-labs/global/service.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MODE=global"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Global Swarm service deployed."

