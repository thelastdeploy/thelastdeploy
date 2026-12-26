#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-swarm-node-resource-pressure"

student_exec --step-name "Adjust memory reservation to 16m and wait for 1/1 convergence" \
  --cmd 'docker service update --detach=true --reserve-memory 16m swops-heavy-svc
REPS=""
for _ in $(seq 1 20); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-heavy-svc\"{print \$2}")
  [ "$REPS" = "1/1" ] && break
  sleep 1
done
printf "FIXED_RESERVATION=16m\nREPLICAS=%s\n" "$REPS" > "$HOME/swops-labs/res-pressure/status.txt"
cat "$HOME/swops-labs/res-pressure/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=1/1"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm node resource pressure diagnosed and resolved."

