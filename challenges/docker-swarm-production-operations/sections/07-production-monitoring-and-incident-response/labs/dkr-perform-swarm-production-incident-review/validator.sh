#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/incident-review/review.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^QUORUM_INTACT=true$" "$OUT" || { echo "FAIL: QUORUM_INTACT=true missing"; exit 1; }
grep -q "^DRAINED_NODE=wrk-1$" "$OUT" || { echo "FAIL: DRAINED_NODE=wrk-1 missing"; exit 1; }
grep -q "^PAUSED_SERVICE=checkout-api$" "$OUT" || { echo "FAIL: PAUSED_SERVICE=checkout-api missing"; exit 1; }
grep -q "^RECOMMENDED_FAILURE_ACTION=rollback$" "$OUT" || { echo "FAIL: RECOMMENDED_FAILURE_ACTION=rollback missing"; exit 1; }

echo "PASS: Swarm production incident review completed."

