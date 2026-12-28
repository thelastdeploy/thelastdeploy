#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/layout-dir/blob-count.txt"
EXPECTED=$(ls -1 "$HOME/oci-labs/layout-dir/bundle/blobs/sha256" | wc -l)

if [ ! -f "$OUT" ] || [ "$(tr -d ' \r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected blob count '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: OCI Image Layout directory explored ($EXPECTED blobs)."

