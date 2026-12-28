#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/redeploy/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service inspect -f '{{.Spec.Mode.Replicated.Replicas}}' sw-legacy-svc 2>/dev/null || echo 0)
ENV_STR=$(docker service inspect -f '{{.Spec.TaskTemplate.ContainerSpec.Env}}' sw-legacy-svc 2>/dev/null || true)
if [[ "$REPS" -ne 2 ]] || ! echo "$ENV_STR" | grep -q "LEGACY=0"; then
  echo "FAIL: sw-legacy-svc must have 2 replicas and LEGACY=0."
  exit 1
fi

grep -q "^REDEPLOYED=true$" "$OUT" || { echo "FAIL: REDEPLOYED=true missing"; exit 1; }
grep -q "^REPLICAS=2$" "$OUT" || { echo "FAIL: REPLICAS=2 missing"; exit 1; }

echo "PASS: Swarm service removed and redeployed."

