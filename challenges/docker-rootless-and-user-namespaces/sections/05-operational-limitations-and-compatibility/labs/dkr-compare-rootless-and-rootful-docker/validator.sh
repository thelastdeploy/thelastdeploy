#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/compare-modes/comparison-result.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "protects_against_daemon_compromise=profile_b" "$OUT" || ! grep -qx "rootful_with_userns_remap=profile_a" "$OUT"; then
  echo "FAIL: $OUT does not contain expected comparison keys."
  exit 1
fi

echo "PASS: Rootless Docker and rootful userns-remap models compared accurately."

