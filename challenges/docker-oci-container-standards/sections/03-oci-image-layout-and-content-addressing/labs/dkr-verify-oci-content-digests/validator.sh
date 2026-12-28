#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/verify-digests/digest-check.txt"
BAD="000000000000000000000000000000000000000000000000000000000000dead"

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "corrupted=$BAD" ]; then
  echo "FAIL: Expected 'corrupted=$BAD' in $OUT."
  exit 1
fi

echo "PASS: Tampered OCI blob detected via SHA-256 content-addressing check."

