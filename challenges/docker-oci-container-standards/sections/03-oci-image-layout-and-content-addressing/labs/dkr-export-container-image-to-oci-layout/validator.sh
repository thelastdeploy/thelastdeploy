#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/oci-labs/export-oci/oci-out"
if [ ! -f "$DIR/oci-layout" ] || [ ! -f "$DIR/index.json" ] || [ ! -d "$DIR/blobs/sha256" ]; then
  echo "FAIL: $DIR does not contain a valid unpacked OCI image layout (oci-layout, index.json, blobs/sha256)."
  exit 1
fi

echo "PASS: Container image exported and unpacked to OCI Image Layout."

