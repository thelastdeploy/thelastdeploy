#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/sc-labs/verify-wf"
if [ ! -x "$DIR/verify-image.sh" ]; then
  echo "FAIL: $DIR/verify-image.sh does not exist or is not executable."
  exit 1
fi

if ! "$DIR/verify-image.sh" localhost:5000/sc-wf-app:1.0 >/dev/null 2>&1; then
  echo "FAIL: verify-image.sh failed on valid signed non-root image localhost:5000/sc-wf-app:1.0."
  exit 1
fi

if [ ! -f "$DIR/wf-result.txt" ]; then
  echo "FAIL: $DIR/wf-result.txt not found."
  exit 1
fi

echo "PASS: Secure image verification workflow script verified."

