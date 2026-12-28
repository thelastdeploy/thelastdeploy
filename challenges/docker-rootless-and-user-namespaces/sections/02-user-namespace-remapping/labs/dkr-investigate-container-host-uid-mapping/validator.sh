#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/uid-map/mapped-uids.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "container_0=165536" "$OUT" || ! grep -qx "container_1000=166536" "$OUT"; then
  echo "FAIL: $OUT must contain 'container_0=165536' and 'container_1000=166536'."
  exit 1
fi

echo "PASS: Container-to-host UID mapping calculated accurately."

