#!/usr/bin/env bash
set -euo pipefail

if ! docker buildx ls 2>/dev/null | grep -E "^mp-switch-target\*" >/dev/null 2>&1; then
  echo "FAIL: 'mp-switch-target' is not the active Buildx builder (*). Run: docker buildx use mp-switch-target"
  exit 1
fi

echo "PASS: Switched active Buildx builder to 'mp-switch-target'."

