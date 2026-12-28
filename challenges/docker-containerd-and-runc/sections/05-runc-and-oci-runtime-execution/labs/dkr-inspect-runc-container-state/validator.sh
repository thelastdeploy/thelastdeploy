#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/runc-state/state.json"
if [ ! -f "$OUT" ] || ! jq -e '.id=="cr-runc-state" and .status=="created"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain runc state JSON with id='cr-runc-state' and status='created'."
  exit 1
fi

if runc state cr-runc-state >/dev/null 2>&1; then
  echo "FAIL: cr-runc-state still exists; delete it with 'runc delete -f cr-runc-state'."
  exit 1
fi

echo "PASS: runc create, state, and delete lifecycle verified."

