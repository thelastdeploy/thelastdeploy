#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/oci-labs/rt-validate"
SCRIPT="$DIR/validate-oci.sh"

if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if ! "$SCRIPT" "$DIR/good-config.json" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT failed on valid good-config.json."
  exit 1
fi

if "$SCRIPT" "$DIR/bad-config.json" >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT passed invalid bad-config.json."
  exit 1
fi

echo "PASS: OCI runtime config.json validator script verified."

