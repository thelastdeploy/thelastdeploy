#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bx-labs/debug-plat/Dockerfile"
TAR="$HOME/bx-labs/debug-plat/out.tar"

if ! grep -q "ARG TARGETPLATFORM" "$DF"; then
  echo "FAIL: $DF must declare 'ARG TARGETPLATFORM'."
  exit 1
fi

if [ ! -f "$TAR" ]; then
  echo "FAIL: $TAR not found."
  exit 1
fi

echo "PASS: Buildx platform build failure fixed and exported."

