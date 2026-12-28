#!/bin/bash
# validator.sh — dockerfile-fundamentals / 03-image-metadata-and-runtime-defaults / dkr-configure-image-environment-variables
set -euo pipefail

if ! docker image inspect df-env:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-env:1.0' not found."
  exit 1
fi

ENVS=$(docker image inspect df-env:1.0 --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_MODE=production'; then
  echo "FAIL: APP_MODE=production not found in image Config.Env."
  exit 1
fi

if ! echo "$ENVS" | grep -qx 'APP_PORT=9090'; then
  echo "FAIL: APP_PORT=9090 not found in image Config.Env."
  exit 1
fi

echo "PASS: Image ENV defaults verified."
exit 0

