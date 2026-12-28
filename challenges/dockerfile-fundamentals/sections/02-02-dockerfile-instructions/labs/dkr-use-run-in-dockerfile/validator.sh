#!/bin/bash
# validator.sh — dockerfile-fundamentals / 02-dockerfile-instructions / dkr-use-run-in-dockerfile
set -euo pipefail

if [ ! -f "$HOME/df-labs/run/Dockerfile" ]; then
  echo "FAIL: $HOME/df-labs/run/Dockerfile not found."
  exit 1
fi

if ! docker image inspect df-run:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-run:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm df-run:1.0 cat /opt/app/status.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "ready" ]; then
  echo "FAIL: Expected /opt/app/status.txt inside df-run:1.0 to contain 'ready', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: RUN instruction in Dockerfile verified."
exit 0

