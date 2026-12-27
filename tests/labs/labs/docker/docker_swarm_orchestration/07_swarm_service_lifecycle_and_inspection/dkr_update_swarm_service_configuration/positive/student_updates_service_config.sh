#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-update-swarm-service-configuration"

student_exec --step-name "Update Swarm service replicas, env, and labels" \
  --cmd 'docker service update --detach=true --replicas 2 --env-rm ENV_MODE --env-add ENV_MODE=staging --label-add team=platform sw-cfg-upd && printf "REPLICAS=2\nENV_MODE=staging\nTEAM_LABEL=platform\n" > "$HOME/sw-labs/update-cfg/updated.txt" && cat "$HOME/sw-labs/update-cfg/updated.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "TEAM_LABEL=platform"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service configuration updated."

