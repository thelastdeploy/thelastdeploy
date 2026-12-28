#!/usr/bin/env bash
set -euo pipefail

RAW="$HOME/bx-labs/index-verify/raw-index.json"
SUM="$HOME/bx-labs/index-verify/index-summary.txt"

if [ ! -f "$RAW" ] || [ ! -f "$SUM" ]; then
  echo "FAIL: Both $RAW and $SUM must exist."
  exit 1
fi

if ! grep -qE "image\.index\.v1\+json|manifest\.list\.v2\+json" "$SUM"; then
  echo "FAIL: $SUM does not contain an OCI image index or manifest list mediaType."
  exit 1
fi

echo "PASS: Raw OCI image index verified."

