#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/oci-labs/layout-compat"
SCRIPT="$DIR/check-layout.sh"
if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if ! "$SCRIPT" "$DIR/valid-oci" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT failed on valid-oci."
  exit 1
fi

if "$SCRIPT" "$DIR/invalid-oci" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT passed invalid-oci."
  exit 1
fi

echo "PASS: OCI Image Layout compatibility validator verified."

