#!/usr/bin/env bash
set -euo pipefail

SCRIPT="$HOME/sc-labs/allowlist/check-source.sh"
if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if ! "$SCRIPT" "localhost:5000/app:1.0" >/dev/null 2>&1 || ! "$SCRIPT" "docker.io/library/alpine:3.18.5" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT rejected an allowed image source."
  exit 1
fi

if "$SCRIPT" "evil.registry.io/app:latest" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT allowed an untrusted registry source."
  exit 1
fi

echo "PASS: Image source allowlist check verified."

