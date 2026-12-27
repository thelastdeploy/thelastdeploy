#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-manage-swarm-node-availability"

student_exec --step-name "Transition Swarm node availability pause -> active" \
  --cmd 'docker node update --availability pause $(docker node inspect self -f "{{.ID}}") && P=$(docker node inspect self -f "{{.Spec.Availability}}") && docker node update --availability active $(docker node inspect self -f "{{.ID}}") && R=$(docker node inspect self -f "{{.Spec.Availability}}") && printf "PAUSED_STATE=%s\nRESTORED_STATE=%s\n" "$P" "$R" > "$HOME/sw-labs/availability/state.txt" && cat "$HOME/sw-labs/availability/state.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RESTORED_STATE=active"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm node availability transitions verified."

