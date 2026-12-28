#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/cmp-impl/comparison.txt"
if [ ! -f "$OUT" ] || ! grep -qx "docker_entrypoint=manifest.json" "$OUT" || ! grep -qx "oci_entrypoint=index.json" "$OUT"; then
  echo "FAIL: $OUT must contain 'docker_entrypoint=manifest.json' and 'oci_entrypoint=index.json'."
  exit 1
fi

echo "PASS: Docker save vs. OCI Image Layout formats compared."

