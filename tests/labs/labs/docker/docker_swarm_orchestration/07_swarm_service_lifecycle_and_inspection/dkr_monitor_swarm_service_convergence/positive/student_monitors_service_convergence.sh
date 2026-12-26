#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-monitor-swarm-service-convergence"

student_exec --step-name "Deploy 3-replica service and wait for 3/3 convergence" \
  --cmd 'docker service create --detach=true --name sw-conv-svc --replicas 3 alpine:3.19 sleep 3600
REPS=""
for _ in $(seq 1 45); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"sw-conv-svc\"{print \$2}")
  [ "$REPS" = "3/3" ] && break
  sleep 1
done
printf "SERVICE=sw-conv-svc\nREPLICAS=%s\nCONVERGED=true\n" "$REPS" > "$HOME/sw-labs/converge/report.txt"
cat "$HOME/sw-labs/converge/report.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "REPLICAS=3/3"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service convergence verified."

