#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-reactivate-node-after-maintenance"

student_exec --step-name "Reactivate Swarm node and wait for 2/2 convergence" \
  --cmd 'docker node update --availability active $(docker node inspect self -f "{{.ID}}")
REPS=""
for _ in $(seq 1 20); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-react-svc\"{print \$2}")
  [ "$REPS" = "2/2" ] && break
  sleep 1
done
printf "AVAILABILITY=active\nREPLICAS=%s\n" "$REPS" > "$HOME/swops-labs/reactivate/state.txt"
cat "$HOME/swops-labs/reactivate/state.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=2/2"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Node reactivated and service converged."

