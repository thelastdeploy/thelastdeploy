#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/mgr-failure/recovery-plan.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^QUORUM_REQUIRED=2$" "$OUT" || { echo "FAIL: QUORUM_REQUIRED=2 missing"; exit 1; }
grep -q "^SURVIVING_MANAGERS=1$" "$OUT" || { echo "FAIL: SURVIVING_MANAGERS=1 missing"; exit 1; }
grep -q "^QUORUM_LOST=true$" "$OUT" || { echo "FAIL: QUORUM_LOST=true missing"; exit 1; }
grep -q "^RECOVERY_COMMAND=docker swarm init --force-new-cluster$" "$OUT" || { echo "FAIL: RECOVERY_COMMAND missing"; exit 1; }

echo "PASS: Swarm manager failure recovery plan verified."

