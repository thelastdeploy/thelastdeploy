#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/lifecycle/states.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "created_status=created created_pid=0" "$OUT" || ! grep -q "started_status=running" "$OUT"; then
  echo "FAIL: $OUT must record 'created_status=created created_pid=0' and 'started_status=running'."
  exit 1
fi

if [ "$(docker inspect --format '{{.State.Status}}' rti-lifecycle 2>/dev/null || true)" != "running" ]; then
  echo "FAIL: Container 'rti-lifecycle' should be running."
  exit 1
fi

echo "PASS: Container creation and startup lifecycle traced."

