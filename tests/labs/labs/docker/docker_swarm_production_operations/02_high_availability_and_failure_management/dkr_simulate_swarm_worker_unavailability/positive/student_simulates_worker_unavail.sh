#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-simulate-swarm-worker-unavailability"

student_exec --step-name "Drain node, observe pending task, and restore active availability" \
  --cmd 'docker node update --availability drain $(docker node inspect self -f "{{.ID}}")
PEND=0
for _ in $(seq 1 10); do
  PEND=$(docker service ps --format "{{.CurrentState}}" swops-unavail-svc | grep -c "^Pending" || true)
  [ "$PEND" -ge 1 ] && break
  sleep 1
done
printf "DRAINED_AVAILABILITY=drain\nPENDING_TASKS=%s\n" "$PEND" > "$HOME/swops-labs/worker-unavail/sim.txt"
docker node update --availability active $(docker node inspect self -f "{{.ID}}")
cat "$HOME/swops-labs/worker-unavail/sim.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DRAINED_AVAILABILITY=drain"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm node unavailability simulated and restored."

