#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-perform-swarm-production-incident-review"

student_exec --step-name "Analyze incident bundle and write post-incident review" \
  --cmd 'grep -q "checkout-api" "$HOME/swops-labs/incident-review/bundle.txt" && cat << "EOF" > "$HOME/swops-labs/incident-review/review.txt"
QUORUM_INTACT=true
DRAINED_NODE=wrk-1
PAUSED_SERVICE=checkout-api
RECOMMENDED_FAILURE_ACTION=rollback
EOF
cat "$HOME/swops-labs/incident-review/review.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RECOMMENDED_FAILURE_ACTION=rollback"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm production incident review completed."

