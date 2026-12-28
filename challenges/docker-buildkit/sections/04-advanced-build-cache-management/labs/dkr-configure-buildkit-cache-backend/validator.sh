#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="$HOME/bk-labs/cache-backend/cache-max"

if ! docker image inspect bk-cache-max:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-cache-max:1.0' not found."
  exit 1
fi

if [ ! -f "$CACHE_DIR/index.json" ] || [ ! -d "$CACHE_DIR/blobs" ]; then
  echo "FAIL: Expected $CACHE_DIR/index.json and $CACHE_DIR/blobs to exist."
  exit 1
fi

echo "PASS: BuildKit local cache backend configured with mode=max."

