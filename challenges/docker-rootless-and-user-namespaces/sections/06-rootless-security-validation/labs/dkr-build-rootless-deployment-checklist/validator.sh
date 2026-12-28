#!/usr/bin/env bash
set -euo pipefail

SCRIPT="$HOME/rl-labs/rl-checklist/check-rootless.sh"
OUT="$HOME/rl-labs/rl-checklist/checklist-result.txt"

if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "newuidmap=" "$OUT" || ! grep -q "subuid=" "$OUT" || ! grep -q "cgroupv2=" "$OUT"; then
  echo "FAIL: $OUT must contain newuidmap=, subuid=, and cgroupv2= lines."
  exit 1
fi

echo "PASS: Rootless deployment checklist script created and executed."

