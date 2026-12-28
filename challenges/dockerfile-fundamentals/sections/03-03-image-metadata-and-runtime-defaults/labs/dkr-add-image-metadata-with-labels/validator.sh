#!/bin/bash
# validator.sh — dockerfile-fundamentals / 03-image-metadata-and-runtime-defaults / dkr-add-image-metadata-with-labels
set -euo pipefail

if ! docker image inspect df-labels:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-labels:1.0' not found."
  exit 1
fi

MAINT=$(docker image inspect df-labels:1.0 --format '{{index .Config.Labels "maintainer"}}')
VER=$(docker image inspect df-labels:1.0 --format '{{index .Config.Labels "version"}}')

if [ "$MAINT" != "platform-team" ]; then
  echo "FAIL: Expected label maintainer='platform-team', got '$MAINT'."
  exit 1
fi

if [ "$VER" != "1.0" ]; then
  echo "FAIL: Expected label version='1.0', got '$VER'."
  exit 1
fi

echo "PASS: Image LABEL metadata verified."
exit 0

