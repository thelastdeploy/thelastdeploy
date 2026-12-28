#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/upd-fail/config.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

FA=$(docker service inspect -f '{{.Spec.UpdateConfig.FailureAction}}' swops-ufp-svc 2>/dev/null || true)
MR=$(docker service inspect -f '{{.Spec.UpdateConfig.MaxFailureRatio}}' swops-ufp-svc 2>/dev/null || echo 0)
if [[ "$FA" != "rollback" || "$MR" != "0.25" ]]; then
  echo "FAIL: Expected FailureAction=rollback and MaxFailureRatio=0.25 (got $FA / $MR)."
  exit 1
fi

grep -q "^FAILURE_ACTION=rollback$" "$OUT" || { echo "FAIL: FAILURE_ACTION=rollback missing"; exit 1; }
grep -q "^MAX_FAILURE_RATIO=0.25$" "$OUT" || { echo "FAIL: MAX_FAILURE_RATIO=0.25 missing"; exit 1; }

echo "PASS: Swarm update failure policy configured."

