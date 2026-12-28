#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/bx-labs/bx-cache"
if [ ! -f "$DIR/bx-cache/index.json" ]; then
  echo "FAIL: $DIR/bx-cache/index.json not found."
  exit 1
fi

if [ ! -f "$DIR/warm-rebuild.log" ] || ! grep -q "CACHED" "$DIR/warm-rebuild.log"; then
  echo "FAIL: $DIR/warm-rebuild.log does not show CACHED steps from cache import."
  exit 1
fi

echo "PASS: Multi-platform Buildx cache exported and imported."

