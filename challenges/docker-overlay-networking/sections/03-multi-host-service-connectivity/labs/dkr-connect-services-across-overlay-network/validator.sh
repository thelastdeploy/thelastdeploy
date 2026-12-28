#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/connect-svc/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker service inspect on-backend >/dev/null 2>&1 || { echo "FAIL: Service on-backend not found."; exit 1; }
docker service inspect on-client >/dev/null 2>&1 || { echo "FAIL: Service on-client not found."; exit 1; }

NODES=$(docker node ls -q | wc -l | tr -d ' ')
CAP="no"
[[ "$NODES" -ge 2 ]] && CAP="yes"

grep -q "^NETWORK=on-svc-net$" "$OUT" || { echo "FAIL: NETWORK=on-svc-net missing"; exit 1; }
grep -q "^SWARM_NODES=$NODES$" "$OUT" || { echo "FAIL: SWARM_NODES mismatch (expected $NODES)"; exit 1; }
grep -q "^CROSS_HOST_CAPABLE=$CAP$" "$OUT" || { echo "FAIL: CROSS_HOST_CAPABLE mismatch (expected $CAP)"; exit 1; }

echo "PASS: Overlay services connected and node topology recorded."

