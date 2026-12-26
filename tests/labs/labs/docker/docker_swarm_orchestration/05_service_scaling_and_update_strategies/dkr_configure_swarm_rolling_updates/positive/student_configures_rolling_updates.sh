#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-rolling-updates"

student_exec --step-name "Configure rolling update parallelism and start-first order" \
  --cmd 'docker service update --detach=true --update-parallelism 1 --update-delay 2s --update-order start-first --env-add APP_VER=v2 sw-roll-svc && printf "PARALLELISM=1\nORDER=start-first\n" > "$HOME/sw-labs/rolling/update.txt" && cat "$HOME/sw-labs/rolling/update.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ORDER=start-first"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm rolling update configuration verified."

