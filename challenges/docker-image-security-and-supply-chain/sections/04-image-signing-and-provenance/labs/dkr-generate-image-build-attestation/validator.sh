#!/usr/bin/env bash
set -euo pipefail

PROV=$(docker buildx imagetools inspect --format '{{json .Provenance}}' localhost:5000/sc-provenance:1.0 2>/dev/null || true)
if [ -z "$PROV" ] || [ "$PROV" = "null" ] || [ "$PROV" = "{}" ]; then
  echo "FAIL: No provenance attestation found on localhost:5000/sc-provenance:1.0."
  exit 1
fi

echo "PASS: Image build provenance attestation generated and pushed."

