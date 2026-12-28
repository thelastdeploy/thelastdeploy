#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/reschedule/result.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

OLD_CID=$(grep "^OLD_CID=" "$OUT" | cut -d= -f2 || true)
NEW_CID=$(grep "^NEW_CID=" "$OUT" | cut -d= -f2 || true)
if [[ -z "$OLD_CID" || -z "$NEW_CID" || "$OLD_CID" == "$NEW_CID" ]]; then
  echo "FAIL: OLD_CID and NEW_CID must both be recorded and distinct."
  exit 1
fi

CUR_CID=$(docker ps -qf name=swops-resched-svc | head -n1 || true)
if [[ -z "$CUR_CID" ]]; then
  echo "FAIL: No running container found for swops-resched-svc."
  exit 1
fi

echo "PASS: Swarm task rescheduling verified."

