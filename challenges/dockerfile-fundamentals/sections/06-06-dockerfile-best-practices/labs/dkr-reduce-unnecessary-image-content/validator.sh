#!/bin/bash
# validator.sh — dockerfile-fundamentals / 06-dockerfile-best-practices / dkr-reduce-unnecessary-image-content
set -euo pipefail

if [ ! -f "$HOME/df-labs/ignore/.dockerignore" ]; then
  echo "FAIL: $HOME/df-labs/ignore/.dockerignore not found."
  exit 1
fi

if ! docker image inspect df-clean:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-clean:1.0' not found."
  exit 1
fi

if ! docker run --rm df-clean:1.0 test -f /app/app.txt; then
  echo "FAIL: /app/app.txt is missing in df-clean:1.0."
  exit 1
fi

if docker run --rm df-clean:1.0 test -e /app/secret.key; then
  echo "FAIL: /app/secret.key was copied into df-clean:1.0."
  exit 1
fi

if docker run --rm df-clean:1.0 test -e /app/.git; then
  echo "FAIL: /app/.git was copied into df-clean:1.0."
  exit 1
fi

echo "PASS: .dockerignore excluded sensitive and unused files."
exit 0

