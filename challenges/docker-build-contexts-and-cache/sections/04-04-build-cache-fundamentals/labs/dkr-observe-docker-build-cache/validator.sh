#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 04-build-cache-fundamentals / dkr-observe-docker-build-cache
set -euo pipefail

LOG="$HOME/bc-labs/cached_build.log"

if ! docker image inspect bc-cache:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-cache:1.0' not found."
  exit 1
fi

if [ ! -f "$LOG" ] || [ ! -s "$LOG" ]; then
  echo "FAIL: $LOG not found or is empty."
  exit 1
fi

if ! grep -qiE 'CACHED|Using cache' "$LOG"; then
  echo "FAIL: $LOG does not show cached build steps."
  exit 1
fi

echo "PASS: Build cache hits observed and logged."
exit 0

