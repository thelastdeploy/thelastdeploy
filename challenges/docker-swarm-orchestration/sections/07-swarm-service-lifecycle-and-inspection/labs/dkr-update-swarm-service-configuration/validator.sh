#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/update-cfg/updated.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service inspect -f '{{.Spec.Mode.Replicated.Replicas}}' sw-cfg-upd 2>/dev/null || echo 0)
ENV_STR=$(docker service inspect -f '{{.Spec.TaskTemplate.ContainerSpec.Env}}' sw-cfg-upd 2>/dev/null || true)
LBL=$(docker service inspect -f '{{index .Spec.Labels "team"}}' sw-cfg-upd 2>/dev/null || true)

if [[ "$REPS" -ne 2 || "$LBL" != "platform" ]]; then
  echo "FAIL: Expected replicas=2 and team=platform (got $REPS / $LBL)."
  exit 1
fi
echo "$ENV_STR" | grep -q "ENV_MODE=staging" || { echo "FAIL: ENV_MODE=staging not set."; exit 1; }

grep -q "^REPLICAS=2$" "$OUT" || { echo "FAIL: REPLICAS=2 missing"; exit 1; }
grep -q "^ENV_MODE=staging$" "$OUT" || { echo "FAIL: ENV_MODE=staging missing"; exit 1; }
grep -q "^TEAM_LABEL=platform$" "$OUT" || { echo "FAIL: TEAM_LABEL=platform missing"; exit 1; }

echo "PASS: Swarm service configuration updated."

