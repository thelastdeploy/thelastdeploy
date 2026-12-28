#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 03-dockerignore-and-context-exclusion / dkr-exclude-sensitive-files-from-build-context
set -euo pipefail

if ! docker image inspect bc-safe:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-safe:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-safe:1.0 test -f /app/server.txt; then
  echo "FAIL: /app/server.txt is missing in bc-safe:1.0."
  exit 1
fi

for bad in /app/.env /app/creds.pem /app/.ssh; do
  if docker run --rm bc-safe:1.0 test -e "$bad"; then
    echo "FAIL: Sensitive path '$bad' was included in bc-safe:1.0."
    exit 1
  fi
done

echo "PASS: Sensitive files excluded from build context."
exit 0

