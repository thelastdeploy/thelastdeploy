#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/layout-meta/meta.txt"
VER=$(jq -r .imageLayoutVersion "$HOME/oci-labs/layout-meta/bundle/oci-layout")
DIG=$(jq -r '.manifests[0].digest' "$HOME/oci-labs/layout-meta/bundle/index.json")

if [ ! -f "$OUT" ] || ! grep -qx "layout_version=$VER" "$OUT" || ! grep -qx "index_digest=$DIG" "$OUT"; then
  echo "FAIL: $OUT must contain 'layout_version=$VER' and 'index_digest=$DIG'."
  exit 1
fi

echo "PASS: OCI layout metadata and index.json inspected."

