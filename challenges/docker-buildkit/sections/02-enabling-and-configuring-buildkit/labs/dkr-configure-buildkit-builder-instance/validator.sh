#!/usr/bin/env bash
set -euo pipefail

LS_OUT=$(docker buildx ls 2>/dev/null || true)

if ! echo "$LS_OUT" | grep -q "bk-dev-builder"; then
  echo "FAIL: Builder 'bk-dev-builder' not found in docker buildx ls."
  exit 1
fi

if ! echo "$LS_OUT" | grep -E "^bk-dev-builder\*" >/dev/null 2>&1; then
  echo "FAIL: Builder 'bk-dev-builder' is not the active builder (*). Run: docker buildx use bk-dev-builder"
  exit 1
fi

echo "PASS: Builder 'bk-dev-builder' created and set as active."

