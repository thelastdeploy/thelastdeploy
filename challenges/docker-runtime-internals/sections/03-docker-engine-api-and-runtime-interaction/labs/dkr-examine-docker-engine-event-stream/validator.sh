#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/events/actions.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for act in create start die; do
  if ! grep -qx "$act" "$OUT"; then
    echo "FAIL: Missing event action '$act' in $OUT."
    exit 1
  fi
done

echo "PASS: Engine lifecycle event actions (create, start, die) captured."

