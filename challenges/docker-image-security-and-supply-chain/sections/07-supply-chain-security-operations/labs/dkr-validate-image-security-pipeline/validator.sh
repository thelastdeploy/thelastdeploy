#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/sc-labs/pipeline"

if [ ! -f "$DIR/trivy.json" ] || ! jq -e '.ArtifactName=="localhost:5000/sc-pipe:1.0"' "$DIR/trivy.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/trivy.json missing or invalid."
  exit 1
fi

if [ ! -f "$DIR/sbom.cdx.json" ] || ! jq -e '.bomFormat=="CycloneDX"' "$DIR/sbom.cdx.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/sbom.cdx.json missing or invalid."
  exit 1
fi

if [ ! -f "$DIR/cosign-verify.json" ] || ! jq -e '.[0].critical.identity."docker-reference"' "$DIR/cosign-verify.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/cosign-verify.json missing or invalid."
  exit 1
fi

echo "PASS: End-to-end Trivy + Syft + Cosign security pipeline validated."

