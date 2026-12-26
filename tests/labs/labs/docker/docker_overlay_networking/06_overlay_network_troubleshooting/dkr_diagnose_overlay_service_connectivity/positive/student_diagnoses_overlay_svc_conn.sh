#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-overlay-service-connectivity"

student_exec --step-name "Attach on-api-broken to shared overlay network on-net-a" \
  --cmd 'docker service update --detach=true --network-add on-net-a on-api-broken && printf "SHARED_NETWORK=on-net-a\nSERVICES_CONNECTED=true\n" > "$HOME/on-labs/diag-svc/fix.txt" && cat "$HOME/on-labs/diag-svc/fix.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SERVICES_CONNECTED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay service connectivity diagnosed and fixed."

