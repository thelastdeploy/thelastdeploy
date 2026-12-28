#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/mgr-status/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

MGRS=$(docker info --format '{{.Swarm.Managers}}')
LEADER=$(docker node inspect self --format '{{.ManagerStatus.Leader}}')
REACH=$(docker node inspect self --format '{{.ManagerStatus.Reachability}}')

grep -q "^MANAGER_COUNT=$MGRS$" "$OUT" || { echo "FAIL: MANAGER_COUNT mismatch (expected $MGRS)"; exit 1; }
grep -q "^IS_LEADER=$LEADER$" "$OUT" || { echo "FAIL: IS_LEADER mismatch (expected $LEADER)"; exit 1; }
grep -q "^REACHABILITY=$REACH$" "$OUT" || { echo "FAIL: REACHABILITY mismatch (expected $REACH)"; exit 1; }

echo "PASS: Swarm manager status inspected."

