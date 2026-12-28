#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 03-dockerignore-and-context-exclusion / dkr-create-dockerignore-rules
set -euo pipefail

if [ ! -f "$HOME/bc-labs/rules/.dockerignore" ]; then
  echo "FAIL: $HOME/bc-labs/rules/.dockerignore not found."
  exit 1
fi

if ! docker image inspect bc-rules:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-rules:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-rules:1.0 test -f /app/app.py; then
  echo "FAIL: /app/app.py is missing in bc-rules:1.0."
  exit 1
fi

if docker run --rm bc-rules:1.0 test -e /app/debug.log; then
  echo "FAIL: /app/debug.log was not excluded."
  exit 1
fi

if docker run --rm bc-rules:1.0 test -e /app/tmp; then
  echo "FAIL: /app/tmp was not excluded."
  exit 1
fi

echo "PASS: .dockerignore rules excluded logs and tmp directory."
exit 0

