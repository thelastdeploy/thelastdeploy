#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-swarm-service-update-status"

student_exec --step-name "Inspect Swarm service UpdateStatus state and message" \
  --cmd 'USTATE=$(docker service inspect -f "{{.UpdateStatus.State}}" sw-upd-svc) && MSG=$(docker service inspect -f "{{.UpdateStatus.Message}}" sw-upd-svc) && HAS_MSG="false"; [ -n "$MSG" ] && HAS_MSG="true"; printf "STATE=%s\nHAS_MESSAGE=%s\n" "$USTATE" "$HAS_MSG" > "$HOME/sw-labs/update-status/status.txt" && cat "$HOME/sw-labs/update-status/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "HAS_MESSAGE=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service update status inspected."

