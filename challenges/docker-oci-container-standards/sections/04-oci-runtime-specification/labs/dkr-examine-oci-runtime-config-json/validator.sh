#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/oci-labs/rt-spec"
if [ ! -f "$DIR/config.json" ]; then
  echo "FAIL: $DIR/config.json not found. Run 'runc spec' inside $DIR."
  exit 1
fi

VER=$(jq -r .ociVersion "$DIR/config.json")
RPATH=$(jq -r .root.path "$DIR/config.json")

if [ ! -f "$DIR/spec-summary.txt" ] || ! grep -qx "ociVersion=$VER" "$DIR/spec-summary.txt" || ! grep -qx "rootPath=$RPATH" "$DIR/spec-summary.txt"; then
  echo "FAIL: $DIR/spec-summary.txt must contain 'ociVersion=$VER' and 'rootPath=$RPATH'."
  exit 1
fi

echo "PASS: OCI runtime config.json generated and inspected."

