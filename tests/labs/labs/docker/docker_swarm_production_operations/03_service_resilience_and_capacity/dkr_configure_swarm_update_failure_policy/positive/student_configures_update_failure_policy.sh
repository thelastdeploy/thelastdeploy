#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-update-failure-policy"

student_exec --step-name "Create Swarm service with rollback update failure policy" \
  --cmd 'docker service create --detach=true --name swops-ufp-svc --replicas 2 --update-failure-action rollback --update-max-failure-ratio 0.25 alpine:3.19 sleep 3600 && printf "FAILURE_ACTION=rollback\nMAX_FAILURE_RATIO=0.25\n" > "$HOME/swops-labs/upd-fail/config.txt" && cat "$HOME/swops-labs/upd-fail/config.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MAX_FAILURE_RATIO=0.25"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm update failure policy configured."

