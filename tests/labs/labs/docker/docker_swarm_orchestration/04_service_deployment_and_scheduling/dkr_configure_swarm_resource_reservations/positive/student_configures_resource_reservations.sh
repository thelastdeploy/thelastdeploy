#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-resource-reservations"

student_exec --step-name "Deploy Swarm service with memory and CPU reservations/limits" \
  --cmd 'docker service create --detach=true --name sw-res-svc --reserve-memory 32m --limit-memory 64m --reserve-cpu 0.1 --limit-cpu 0.5 alpine:3.19 sleep 3600 && RMEM=$(docker service inspect -f "{{.Spec.TaskTemplate.Resources.Reservations.MemoryBytes}}" sw-res-svc) && LMEM=$(docker service inspect -f "{{.Spec.TaskTemplate.Resources.Limits.MemoryBytes}}" sw-res-svc) && printf "RESERVE_MEM_BYTES=%s\nLIMIT_MEM_BYTES=%s\n" "$RMEM" "$LMEM" > "$HOME/sw-labs/resources/limits.txt" && cat "$HOME/sw-labs/resources/limits.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "LIMIT_MEM_BYTES=67108864"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm resource reservations and limits verified."

