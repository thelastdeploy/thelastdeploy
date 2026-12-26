#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-test-swarm-task-rescheduling"

student_exec --step-name "Remove running task container and wait for Swarm rescheduling" \
  --cmd 'OLD_CID=$(docker ps -qf name=swops-resched-svc | head -n1)
docker rm -f "$OLD_CID"
NEW_CID=""
for _ in $(seq 1 20); do
  CAND=$(docker ps -qf name=swops-resched-svc | head -n1 || true)
  if [ -n "$CAND" ] && [ "$CAND" != "$OLD_CID" ]; then
    NEW_CID="$CAND"
    break
  fi
  sleep 1
done
printf "OLD_CID=%s\nNEW_CID=%s\n" "$OLD_CID" "$NEW_CID" > "$HOME/swops-labs/reschedule/result.txt"
cat "$HOME/swops-labs/reschedule/result.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "NEW_CID="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm task rescheduling verified."

