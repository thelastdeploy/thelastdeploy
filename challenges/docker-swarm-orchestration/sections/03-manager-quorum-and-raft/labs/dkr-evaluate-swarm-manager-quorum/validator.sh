#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/quorum/quorum.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

N=$(docker info --format '{{.Swarm.Managers}}')
Q=$(( N / 2 + 1 ))
FT=$(( (N - 1) / 2 ))

grep -q "^LIVE_MANAGERS=$N$" "$OUT" || { echo "FAIL: LIVE_MANAGERS mismatch (expected $N)"; exit 1; }
grep -q "^LIVE_QUORUM=$Q$" "$OUT" || { echo "FAIL: LIVE_QUORUM mismatch (expected $Q)"; exit 1; }
grep -q "^LIVE_FAULT_TOLERANCE=$FT$" "$OUT" || { echo "FAIL: LIVE_FAULT_TOLERANCE mismatch (expected $FT)"; exit 1; }
grep -q "^THREE_MGR_FAULT_TOLERANCE=1$" "$OUT" || { echo "FAIL: THREE_MGR_FAULT_TOLERANCE=1 missing"; exit 1; }
grep -q "^FIVE_MGR_FAULT_TOLERANCE=2$" "$OUT" || { echo "FAIL: FIVE_MGR_FAULT_TOLERANCE=2 missing"; exit 1; }

echo "PASS: Swarm manager quorum evaluated."

