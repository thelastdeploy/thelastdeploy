#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="$HOME/bk-labs/enable-bk/build.log"

if ! docker image inspect bk-hello:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-hello:1.0' was not found."
  exit 1
fi

if [ ! -f "$LOG_FILE" ]; then
  echo "FAIL: $LOG_FILE does not exist."
  exit 1
fi

if ! grep -q "load build definition" "$LOG_FILE"; then
  echo "FAIL: $LOG_FILE does not show BuildKit build output ('load build definition'). Use DOCKER_BUILDKIT=1 and --progress=plain."
  exit 1
fi

echo "PASS: Image bk-hello:1.0 built with BuildKit and build log captured."

