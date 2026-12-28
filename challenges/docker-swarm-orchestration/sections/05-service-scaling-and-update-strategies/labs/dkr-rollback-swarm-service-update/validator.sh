#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/rollback/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ENV_STR=$(docker service inspect -f '{{.Spec.TaskTemplate.ContainerSpec.Env}}' sw-rb-svc 2>/dev/null || true)
USTATE=$(docker service inspect -f '{{.UpdateStatus.State}}' sw-rb-svc 2>/dev/null || true)
echo "$ENV_STR" | grep -q "RELEASE=v1" || { echo "FAIL: RELEASE=v1 not restored (got $ENV_STR)."; exit 1; }
if [[ "$USTATE" != "rollback_completed" ]]; then
  echo "FAIL: Expected UpdateStatus.State=rollback_completed (got $USTATE)."
  exit 1
fi

grep -q "^RESTORED_ENV=RELEASE=v1$" "$OUT" || { echo "FAIL: RESTORED_ENV=RELEASE=v1 missing"; exit 1; }
grep -q "^UPDATE_STATE=rollback_completed$" "$OUT" || { echo "FAIL: UPDATE_STATE=rollback_completed missing"; exit 1; }

echo "PASS: Swarm service update rolled back."

