#!/bin/bash
# validator.sh — dockerfile-fundamentals / 03-image-metadata-and-runtime-defaults / dkr-configure-working-directory
set -euo pipefail

if ! docker image inspect df-workdir:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-workdir:1.0' not found."
  exit 1
fi

WD=$(docker image inspect df-workdir:1.0 --format '{{.Config.WorkingDir}}')
if [ "$WD" != "/usr/src/app" ]; then
  echo "FAIL: Expected WorkingDir='/usr/src/app', got '$WD'."
  exit 1
fi

OUT=$(docker run --rm df-workdir:1.0 | tr -d '\r\n' | xargs)
if [ "$OUT" != "/usr/src/app" ]; then
  echo "FAIL: Expected container pwd output '/usr/src/app', got '$OUT'."
  exit 1
fi

echo "PASS: WORKDIR configured and verified."
exit 0

