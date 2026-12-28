#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-tasks/tasks.txt"
CID=$(docker inspect --format '{{.Id}}' cr-task-ctr)

if [ ! -f "$OUT" ] || ! grep -q "$CID" "$OUT" || ! grep -q "RUNNING" "$OUT"; then
  echo "FAIL: $OUT must contain RUNNING task $CID from ctr -n moby tasks ls."
  exit 1
fi

echo "PASS: containerd running tasks inspected."

