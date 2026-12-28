#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/sbom-gen/sbom.json"
if [ ! -f "$OUT" ] || ! jq -e '.artifacts | length >= 1' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must be a valid Syft JSON SBOM with artifacts."
  exit 1
fi

echo "PASS: Syft JSON SBOM generated for sc-sbom-img:1.0."

