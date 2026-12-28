#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/rl-labs/userns-cfg"
if [ ! -f "$DIR/daemon.json" ] || [ ! -f "$DIR/subuid" ]; then
  echo "FAIL: Missing daemon.json or subuid in $DIR."
  exit 1
fi

REMAP=$(jq -r '.["userns-remap"] // empty' "$DIR/daemon.json" 2>/dev/null || true)
if [ "$REMAP" != "dockremap" ]; then
  echo "FAIL: Expected \"userns-remap\": \"dockremap\" in $DIR/daemon.json, got '$REMAP'."
  exit 1
fi

if ! grep -qx "dockremap:200000:65536" "$DIR/subuid"; then
  echo "FAIL: $DIR/subuid must contain 'dockremap:200000:65536'."
  exit 1
fi

echo "PASS: Staged userns-remap daemon.json and subuid configured."

