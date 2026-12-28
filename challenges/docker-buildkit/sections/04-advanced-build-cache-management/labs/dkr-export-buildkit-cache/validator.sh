#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="$HOME/bk-labs/cache-export/bk-cache"

if ! docker image inspect bk-cache-exp:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-cache-exp:1.0' not found. Did you pass --load?"
  exit 1
fi

if [ ! -f "$CACHE_DIR/index.json" ]; then
  echo "FAIL: $CACHE_DIR/index.json not found. Export cache with --cache-to type=local,dest=./bk-cache."
  exit 1
fi

echo "PASS: BuildKit cache exported to $CACHE_DIR and image loaded."

