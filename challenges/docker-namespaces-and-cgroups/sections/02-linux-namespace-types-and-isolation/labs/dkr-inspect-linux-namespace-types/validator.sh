#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/ns-types/ns-list.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for ns in pid net mnt ipc uts user cgroup; do
  if ! grep -qx "$ns" "$OUT"; then
    echo "FAIL: Missing namespace '$ns' in $OUT."
    exit 1
  fi
done

echo "PASS: Linux namespace types inspected."

