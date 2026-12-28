#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 05-build-cache-optimization-and-debugging / dkr-optimize-dockerfile-layer-cache
set -euo pipefail

DF="$HOME/bc-labs/opt/Dockerfile"

if ! docker image inspect bc-opt:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-opt:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-opt:1.0 sh -c 'test -f /opt/deps/manifest.txt && test -f /app/src/main.txt'; then
  echo "FAIL: Expected /opt/deps/manifest.txt and /app/src/main.txt inside bc-opt:1.0."
  exit 1
fi

if docker run --rm bc-opt:1.0 test -e /app/src/scratch.tmp; then
  echo "FAIL: /app/src/scratch.tmp was not excluded by .dockerignore."
  exit 1
fi

RUN_LINE=$(grep -nE '^[[:space:]]*RUN[[:space:]]+' "$DF" | head -n1 | cut -d: -f1 || true)
COPY_LINE=$(grep -nE '^[[:space:]]*COPY[[:space:]]+' "$DF" | head -n1 | cut -d: -f1 || true)

if [ -z "$RUN_LINE" ] || [ -z "$COPY_LINE" ] || [ "$RUN_LINE" -ge "$COPY_LINE" ]; then
  echo "FAIL: RUN must appear before COPY in $DF."
  exit 1
fi

echo "PASS: Dockerfile layer cache and .dockerignore optimized."
exit 0

