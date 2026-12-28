#!/bin/bash
set -euo pipefail

BASE="$HOME/swops-labs/restore"
if [[ ! -f "$BASE/target/swarm/raft/state.snap" || ! -f "$BASE/target/swarm/certificates/swarm-root-ca.crt" ]]; then
  echo "FAIL: Restored Swarm files missing under $BASE/target/swarm."
  exit 1
fi
grep -q "^RESTORED=true$" "$BASE/status.txt" 2>/dev/null || { echo "FAIL: RESTORED=true missing in $BASE/status.txt"; exit 1; }

echo "PASS: Swarm manager state restored into isolated target."

