#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/bx-labs/compare-strategy"
if [ ! -f "$DIR/cross.tar" ]; then
  echo "FAIL: $DIR/cross.tar not found."
  exit 1
fi

if [ ! -f "$DIR/comparison.txt" ] || ! grep -q "strategy=BUILDPLATFORM" "$DIR/comparison.txt"; then
  echo "FAIL: $DIR/comparison.txt must contain 'strategy=BUILDPLATFORM'."
  exit 1
fi

echo "PASS: Cross-compilation strategy built and compared."

