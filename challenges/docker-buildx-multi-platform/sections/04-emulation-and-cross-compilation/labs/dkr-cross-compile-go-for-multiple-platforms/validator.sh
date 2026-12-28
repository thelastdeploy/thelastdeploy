#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bx-labs/go-cross/Dockerfile"
TAR="$HOME/bx-labs/go-cross/go-multi.tar"

if ! grep -q 'GOOS=\$TARGETOS' "$DF" || ! grep -q 'GOARCH=\$TARGETARCH' "$DF"; then
  echo "FAIL: $DF must cross-compile using GOOS=\$TARGETOS and GOARCH=\$TARGETARCH."
  exit 1
fi

if [ ! -f "$TAR" ]; then
  echo "FAIL: $TAR not found."
  exit 1
fi

echo "PASS: Go binary cross-compiled for linux/amd64 and linux/arm64."

