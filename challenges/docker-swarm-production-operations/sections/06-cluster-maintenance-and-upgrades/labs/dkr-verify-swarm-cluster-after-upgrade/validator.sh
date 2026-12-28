#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/post-upgrade/verify.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ST=$(docker node inspect self -f '{{.Status.State}}')
AV=$(docker node inspect self -f '{{.Spec.Availability}}')
RC=$(docker node inspect self -f '{{.ManagerStatus.Reachability}}')
RP=$(docker service ls --format '{{.Name}} {{.Replicas}}' | awk '$1=="swops-verify-svc"{print $2}' 2>/dev/null || true)

if [[ "$ST" != "ready" || "$AV" != "active" || "$RC" != "reachable" || "$RP" != "2/2" ]]; then
  echo "FAIL: Cluster post-upgrade checks not healthy ($ST / $AV / $RC / $RP)."
  exit 1
fi

grep -q "^NODE_STATE=ready$" "$OUT" || { echo "FAIL: NODE_STATE=ready missing"; exit 1; }
grep -q "^NODE_AVAILABILITY=active$" "$OUT" || { echo "FAIL: NODE_AVAILABILITY=active missing"; exit 1; }
grep -q "^MANAGER_REACHABILITY=reachable$" "$OUT" || { echo "FAIL: MANAGER_REACHABILITY=reachable missing"; exit 1; }
grep -q "^SERVICE_REPLICAS=2/2$" "$OUT" || { echo "FAIL: SERVICE_REPLICAS=2/2 missing"; exit 1; }

echo "PASS: Post-upgrade Swarm cluster health verified."

