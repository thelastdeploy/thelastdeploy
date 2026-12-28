#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/digests/digest.txt"
EXPECTED=$(docker inspect --format '{{index .RepoDigests 0}}' localhost:5000/sc-digest:1.0)

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Immutable registry RepoDigest inspected and recorded."

