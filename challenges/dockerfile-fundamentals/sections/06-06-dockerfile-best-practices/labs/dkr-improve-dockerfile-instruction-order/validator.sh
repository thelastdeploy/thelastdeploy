#!/bin/bash
# validator.sh — dockerfile-fundamentals / 06-dockerfile-best-practices / dkr-improve-dockerfile-instruction-order
set -euo pipefail

DF="$HOME/df-labs/order/Dockerfile"

if [ ! -f "$DF" ]; then
  echo "FAIL: $DF not found."
  exit 1
fi

if ! docker image inspect df-ordered:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-ordered:1.0' not found."
  exit 1
fi

if ! docker run --rm df-ordered:1.0 sh -c 'test -f /deps.txt && test -f /app/app.txt'; then
  echo "FAIL: /deps.txt or /app/app.txt missing inside df-ordered:1.0."
  exit 1
fi

RUN_LINE=$(grep -nE '^[[:space:]]*RUN[[:space:]]+' "$DF" | head -n1 | cut -d: -f1 || true)
COPY_LINE=$(grep -nE '^[[:space:]]*COPY[[:space:]]+' "$DF" | head -n1 | cut -d: -f1 || true)

if [ -z "$RUN_LINE" ] || [ -z "$COPY_LINE" ] || [ "$RUN_LINE" -ge "$COPY_LINE" ]; then
  echo "FAIL: RUN instruction must appear before COPY in $DF."
  exit 1
fi

echo "PASS: Dockerfile instruction order improved for caching."
exit 0

