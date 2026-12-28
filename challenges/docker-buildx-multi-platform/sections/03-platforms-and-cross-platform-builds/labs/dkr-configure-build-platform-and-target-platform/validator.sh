#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bx-labs/plat-args/Dockerfile"
TAR="$HOME/bx-labs/plat-args/arm64.tar"

if ! grep -q 'FROM --platform=\$BUILDPLATFORM' "$DF"; then
  echo "FAIL: $DF must use 'FROM --platform=\$BUILDPLATFORM'."
  exit 1
fi

if ! grep -q "ARG TARGETPLATFORM" "$DF"; then
  echo "FAIL: $DF must declare 'ARG TARGETPLATFORM'."
  exit 1
fi

if [ ! -f "$TAR" ]; then
  echo "FAIL: $TAR not found."
  exit 1
fi

echo "PASS: BUILDPLATFORM and TARGETPLATFORM configured and built for linux/arm64."

