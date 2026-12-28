#!/bin/bash
# validator.sh — dockerfile-fundamentals / 02-dockerfile-instructions / dkr-write-your-first-dockerfile
set -euo pipefail

if [ ! -f "$HOME/df-labs/first/Dockerfile" ]; then
  echo "FAIL: $HOME/df-labs/first/Dockerfile not found."
  exit 1
fi

if ! docker image inspect df-first:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-first:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm df-first:1.0 | tr -d '\r\n' | xargs)
if [ "$OUT" != "hello-dockerfile" ]; then
  echo "FAIL: Expected 'hello-dockerfile', got '$OUT'."
  exit 1
fi

echo "PASS: First Dockerfile built and verified."
exit 0

