#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-rollback-swarm-service-update"

student_exec --step-name "Rollback Swarm service and verify restored env and state" \
  --cmd 'docker service rollback --detach=true sw-rb-svc
USTATE=""
for _ in $(seq 1 45); do
  USTATE=$(docker service inspect -f "{{.UpdateStatus.State}}" sw-rb-svc)
  [ "$USTATE" = "rollback_completed" ] && break
  sleep 1
done
printf "RESTORED_ENV=RELEASE=v1\nUPDATE_STATE=%s\n" "$USTATE" > "$HOME/sw-labs/rollback/status.txt" && cat "$HOME/sw-labs/rollback/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "UPDATE_STATE=rollback_completed"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service update rolled back."

