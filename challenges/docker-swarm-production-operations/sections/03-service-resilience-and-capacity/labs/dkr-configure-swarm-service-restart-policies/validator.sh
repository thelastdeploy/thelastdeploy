#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/restart-pol/policy.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

COND=$(docker service inspect -f '{{.Spec.TaskTemplate.RestartPolicy.Condition}}' swops-rp-svc 2>/dev/null || true)
MAX=$(docker service inspect -f '{{.Spec.TaskTemplate.RestartPolicy.MaxAttempts}}' swops-rp-svc 2>/dev/null || echo 0)
if [[ "$COND" != "on-failure" || "$MAX" -ne 3 ]]; then
  echo "FAIL: Expected on-failure and MaxAttempts=3 (got $COND / $MAX)."
  exit 1
fi

grep -q "^CONDITION=on-failure$" "$OUT" || { echo "FAIL: CONDITION=on-failure missing"; exit 1; }
grep -q "^MAX_ATTEMPTS=3$" "$OUT" || { echo "FAIL: MAX_ATTEMPTS=3 missing"; exit 1; }

echo "PASS: Swarm service restart policy configured."

