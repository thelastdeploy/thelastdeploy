#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cr-labs/runc-bundle"
if [ ! -f "$DIR/rootfs/etc/alpine-release" ]; then
  echo "FAIL: $DIR/rootfs does not contain an unpacked Alpine rootfs."
  exit 1
fi

if ! jq -e '.process.terminal==false and .process.args==["/bin/echo","bundle-ok"]' "$DIR/config.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/config.json must set process.terminal=false and process.args=[\"/bin/echo\",\"bundle-ok\"]."
  exit 1
fi

echo "PASS: Disposable OCI runc bundle created."

