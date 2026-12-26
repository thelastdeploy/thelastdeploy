#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-swarm-service-degradation"

student_exec --step-name "Remove invalid placement constraint and wait for 2/2 convergence" \
  --cmd 'docker service update --detach=true --constraint-rm "node.labels.zone==missing-zone" swops-degraded-svc
REPS=""
for _ in $(seq 1 20); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-degraded-svc\"{print \$2}")
  [ "$REPS" = "2/2" ] && break
  sleep 1
done
printf "ROOT_CAUSE=unsatisfied_constraint\nREPLICAS=%s\n" "$REPS" > "$HOME/swops-labs/degraded/resolution.txt"
cat "$HOME/swops-labs/degraded/resolution.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=2/2"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Degraded Swarm service diagnosed and recovered."

