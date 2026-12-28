#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/init/swarm.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

STATE=$(docker info --format '{{.Swarm.LocalNodeState}}')
CTRL=$(docker info --format '{{.Swarm.ControlAvailable}}')
if [[ "$STATE" != "active" || "$CTRL" != "true" ]]; then
  echo "FAIL: Swarm must be active with ControlAvailable=true (got $STATE / $CTRL)."
  exit 1
fi

grep -q "^STATE=active$" "$OUT" || { echo "FAIL: STATE=active missing"; exit 1; }
grep -q "^CONTROL=true$" "$OUT" || { echo "FAIL: CONTROL=true missing"; exit 1; }

echo "PASS: Swarm cluster initialized."

