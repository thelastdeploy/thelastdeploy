#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 02-local-build-contexts-and-file-inclusion / dkr-control-build-context-file-inclusion
set -euo pipefail

if ! docker image inspect bc-scoped:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-scoped:1.0' not found."
  exit 1
fi

if ! docker run --rm bc-scoped:1.0 test -f /app/src/index.txt; then
  echo "FAIL: /app/src/index.txt is missing in bc-scoped:1.0."
  exit 1
fi

if docker run --rm bc-scoped:1.0 test -e /app/extra; then
  echo "FAIL: /app/extra should not be included in bc-scoped:1.0."
  exit 1
fi

echo "PASS: Build context file inclusion scoped to src/."
exit 0

