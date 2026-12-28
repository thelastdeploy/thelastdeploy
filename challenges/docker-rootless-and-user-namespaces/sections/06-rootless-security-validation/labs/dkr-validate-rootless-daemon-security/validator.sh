#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/val-daemon/validation.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for line in "rootless=true" "socket_mode=0600" "tcp_exposed=false"; do
  if ! grep -qx "$line" "$OUT"; then
    echo "FAIL: Missing '$line' in $OUT."
    exit 1
  fi
done

echo "PASS: Rootless daemon security posture validated."

