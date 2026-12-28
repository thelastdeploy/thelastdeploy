#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/sbom-spdx/spdx.json"
if [ ! -f "$OUT" ] || ! jq -e '.spdxVersion and (.packages | length >= 1)' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must be a valid SPDX JSON SBOM."
  exit 1
fi

echo "PASS: SPDX SBOM exported."

