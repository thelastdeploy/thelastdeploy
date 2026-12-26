#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-swarm-overlay-network"

student_exec --step-name "Create Swarm overlay network and verify driver/scope" \
  --cmd 'docker network create --driver overlay on-app-net && DRV=$(docker network inspect -f "{{.Driver}}" on-app-net) && SCOPE=$(docker network inspect -f "{{.Scope}}" on-app-net) && printf "DRIVER=%s\nSCOPE=%s\n" "$DRV" "$SCOPE" > "$HOME/on-labs/create-overlay/result.txt" && cat "$HOME/on-labs/create-overlay/result.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SCOPE=swarm"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm overlay network created."

