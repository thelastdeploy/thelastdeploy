#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 05-build-cache-optimization-and-debugging / dkr-reorder-build-instructions-for-cache
set -euo pipefail

DF="$HOME/bc-labs/reorder/Dockerfile"

if ! docker image inspect bc-reorder:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-reorder:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-reorder:1.0 sh -c 'test -f /s1.txt && test -f /s2.txt && test -f /app/app.txt'; then
  echo "FAIL: Missing /s1.txt, /s2.txt, or /app/app.txt in bc-reorder:1.0."
  exit 1
fi

LAST_RUN=$(grep -nE '^[[:space:]]*RUN[[:space:]]+' "$DF" | tail -n1 | cut -d: -f1 || true)
FIRST_COPY=$(grep -nE '^[[:space:]]*COPY[[:space:]]+' "$DF" | head -n1 | cut -d: -f1 || true)

if [ -z "$LAST_RUN" ] || [ -z "$FIRST_COPY" ] || [ "$LAST_RUN" -ge "$FIRST_COPY" ]; then
  echo "FAIL: Both RUN instructions must appear before COPY in $DF."
  exit 1
fi

echo "PASS: Build instructions reordered for optimal caching."
exit 0

