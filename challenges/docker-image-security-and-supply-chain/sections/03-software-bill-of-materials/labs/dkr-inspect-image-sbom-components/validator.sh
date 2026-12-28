#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/sbom-inspect/components.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for item in "busybox@1.36.1" "openssl@3.1.4" "musl@1.2.4"; do
  if ! grep -qx "$item" "$OUT"; then
    echo "FAIL: Missing '$item' in $OUT."
    exit 1
  fi
done

echo "PASS: CycloneDX SBOM components extracted."

