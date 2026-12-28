#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 03-dockerignore-and-context-exclusion / dkr-debug-unexpected-build-context-files
set -euo pipefail

if ! docker image inspect bc-debug:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-debug:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-debug:1.0 test -f /app/app.conf; then
  echo "FAIL: /app/app.conf is missing in bc-debug:1.0."
  exit 1
fi

for bad in /app/notes.md /app/build-artifacts; do
  if docker run --rm bc-debug:1.0 test -e "$bad"; then
    echo "FAIL: Unexpected path '$bad' was included in bc-debug:1.0."
    exit 1
  fi
done

echo "PASS: Fixed .dockerignore rules and excluded unexpected files."
exit 0

