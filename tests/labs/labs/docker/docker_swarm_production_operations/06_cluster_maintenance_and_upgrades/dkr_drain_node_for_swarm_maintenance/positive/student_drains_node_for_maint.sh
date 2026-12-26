#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-drain-node-for-swarm-maintenance"

student_exec --step-name "Drain Swarm node and wait for running tasks to reach 0" \
  --cmd 'docker node update --availability drain $(docker node inspect self -f "{{.ID}}")
RUN_CNT=1
for _ in $(seq 1 15); do
  RUN_CNT=$(docker ps -qf name=swops-maint-svc | wc -l | tr -d " ")
  [ "$RUN_CNT" -eq 0 ] && break
  sleep 1
done
printf "AVAILABILITY=drain\nRUNNING_TASKS=%s\n" "$RUN_CNT" > "$HOME/swops-labs/drain-maint/state.txt"
cat "$HOME/swops-labs/drain-maint/state.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RUNNING_TASKS=0"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Node drained for maintenance."

