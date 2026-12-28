#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/reg-verify/registry-check.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "dist-app" "$OUT" || ! grep -q "1.0" "$OUT"; then
  echo "FAIL: $OUT must include repository 'dist-app' and tag '1.0'."
  exit 1
fi

echo "PASS: Local registry catalog and tags verified for multi-platform artifact."

