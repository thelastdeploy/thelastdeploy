#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/leader/election.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

MGRS=$(docker info --format '{{.Swarm.Managers}}')
HOST=$(docker node inspect self --format '{{.Description.Hostname}}')
POSSIBLE="no"
[[ "$MGRS" -ge 2 ]] && POSSIBLE="yes"

grep -q "^LEADER_HOSTNAME=$HOST$" "$OUT" || { echo "FAIL: LEADER_HOSTNAME mismatch (expected $HOST)"; exit 1; }
grep -q "^MANAGER_COUNT=$MGRS$" "$OUT" || { echo "FAIL: MANAGER_COUNT mismatch (expected $MGRS)"; exit 1; }
grep -q "^MULTI_MANAGER_ELECTION_POSSIBLE=$POSSIBLE$" "$OUT" || { echo "FAIL: MULTI_MANAGER_ELECTION_POSSIBLE mismatch (expected $POSSIBLE)"; exit 1; }

echo "PASS: Swarm manager leader state observed."

