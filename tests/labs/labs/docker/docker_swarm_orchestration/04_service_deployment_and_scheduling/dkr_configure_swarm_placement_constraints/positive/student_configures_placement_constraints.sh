#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-placement-constraints"

student_exec --step-name "Label Swarm node and deploy constrained service" \
  --cmd 'docker node update --label-add tier=compute $(docker node inspect self -f "{{.ID}}") && docker service create --detach=true --name sw-pinned --constraint "node.labels.tier==compute" alpine:3.19 sleep 3600 && echo "CONSTRAINT=node.labels.tier==compute" > "$HOME/sw-labs/constraints/placement.txt" && cat "$HOME/sw-labs/constraints/placement.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONSTRAINT=node.labels.tier==compute"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm placement constraint configured."

