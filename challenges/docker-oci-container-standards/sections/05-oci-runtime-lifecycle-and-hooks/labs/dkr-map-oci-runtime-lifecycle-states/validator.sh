#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/lifecycle-map/states.json"
if [ ! -f "$OUT" ] || ! jq -e '.create=="created" and .start=="running" and .kill=="stopped" and .delete=="deleted"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT does not match required OCI lifecycle state mappings."
  exit 1
fi

echo "PASS: OCI runtime lifecycle states mapped."

