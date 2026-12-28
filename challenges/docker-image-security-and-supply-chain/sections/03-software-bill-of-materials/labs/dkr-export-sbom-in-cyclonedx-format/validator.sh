#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/sbom-cdx/cdx.json"
if [ ! -f "$OUT" ] || ! jq -e '.bomFormat=="CycloneDX" and (.components | length >= 1)' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must be a valid CycloneDX JSON SBOM."
  exit 1
fi

echo "PASS: CycloneDX SBOM exported."

