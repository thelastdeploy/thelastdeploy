#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/global/service.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

GMODE=$(docker service inspect -f '{{if .Spec.Mode.Global}}global{{end}}' sw-agent 2>/dev/null || true)
if [[ "$GMODE" != "global" ]]; then
  echo "FAIL: sw-agent must be a global service."
  exit 1
fi

grep -q "^SERVICE=sw-agent$" "$OUT" || { echo "FAIL: SERVICE=sw-agent missing"; exit 1; }
grep -q "^MODE=global$" "$OUT" || { echo "FAIL: MODE=global missing"; exit 1; }

echo "PASS: Global Swarm service deployed."

