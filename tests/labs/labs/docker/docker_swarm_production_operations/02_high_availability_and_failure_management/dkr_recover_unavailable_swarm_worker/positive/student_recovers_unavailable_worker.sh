#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-recover-unavailable-swarm-worker"

student_exec --step-name "Restore node to active and wait for 2/2 convergence" \
  --cmd 'docker node update --availability active $(docker node inspect self -f "{{.ID}}")
REPS=""
for _ in $(seq 1 20); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-rec-svc\"{print \$2}")
  [ "$REPS" = "2/2" ] && break
  sleep 1
done
printf "AVAILABILITY=active\nREPLICAS=%s\n" "$REPS" > "$HOME/swops-labs/worker-recover/recovered.txt"
cat "$HOME/swops-labs/worker-recover/recovered.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=2/2"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unavailable Swarm node recovered and service converged."

