#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-practice-swarm-disaster-recovery"

student_exec --step-name "Recreate secret and redeploy service from DR manifest" \
  --cmd 'printf "dr-recovered-2026" | docker secret create swops_dr_key -
docker service create --detach=true --name swops-dr-web --replicas 2 --secret swops_dr_key alpine:3.19 sleep 3600
for _ in $(seq 1 20); do
  REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-dr-web\"{print \$2}")
  [ "$REPS" = "2/2" ] && break
  sleep 1
done
echo "DR_COMPLETE=true" > "$HOME/swops-labs/dr-practice/status.txt"
cat "$HOME/swops-labs/dr-practice/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DR_COMPLETE=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm disaster recovery exercise verified."

