#!/bin/bash
# validator.sh — dockerfile-fundamentals / 05-building-and-running-custom-images / dkr-build-image-with-build-arguments
set -euo pipefail

if ! docker image inspect df-args:2.1 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-args:2.1' not found."
  exit 1
fi

ENVS=$(docker image inspect df-args:2.1 --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_VERSION=2.1.0'; then
  echo "FAIL: Expected APP_VERSION=2.1.0 in Config.Env."
  exit 1
fi

echo "PASS: Build argument ARG baked into image ENV."
exit 0

