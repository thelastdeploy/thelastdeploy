#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/transitions/transitions.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for s in paused running exited; do
  if ! grep -qx "$s" "$OUT"; then
    echo "FAIL: Missing state '$s' in $OUT."
    exit 1
  fi
done

if [ "$(docker inspect --format '{{.State.Status}}' rti-transitions 2>/dev/null || true)" != "exited" ]; then
  echo "FAIL: Container 'rti-transitions' should end in 'exited' state."
  exit 1
fi

echo "PASS: Container runtime state transitions recorded."

