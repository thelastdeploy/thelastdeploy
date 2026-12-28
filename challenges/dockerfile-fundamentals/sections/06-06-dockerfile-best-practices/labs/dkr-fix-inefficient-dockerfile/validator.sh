#!/bin/bash
# validator.sh — dockerfile-fundamentals / 06-dockerfile-best-practices / dkr-fix-inefficient-dockerfile
set -euo pipefail

if ! docker image inspect df-optimized:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-optimized:1.0' not found."
  exit 1
fi

if ! docker run --rm df-optimized:1.0 sh -c 'test -f /opt/build/a && test -f /opt/build/b && test -f /opt/build/c && test -f /opt/build/d'; then
  echo "FAIL: One or more files (/opt/build/a..d) are missing in df-optimized:1.0."
  exit 1
fi

docker image inspect alpine:3.18.5 >/dev/null 2>&1 || docker pull -q alpine:3.18.5 >/dev/null
BASE_LAYERS=$(docker image inspect alpine:3.18.5 --format '{{len .RootFS.Layers}}')
OPT_LAYERS=$(docker image inspect df-optimized:1.0 --format '{{len .RootFS.Layers}}')

if [ "$OPT_LAYERS" -gt $((BASE_LAYERS + 1)) ]; then
  echo "FAIL: Expected at most $((BASE_LAYERS + 1)) layers (1 consolidated RUN), got $OPT_LAYERS."
  exit 1
fi

echo "PASS: Consolidated RUN instructions into a single layer."
exit 0

