#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/sc-labs/cosign-sign"
if [ ! -f "$DIR/cosign.pub" ] || [ ! -f "$DIR/cosign.key" ]; then
  echo "FAIL: cosign.key and cosign.pub not found in $DIR."
  exit 1
fi

if ! docker run --rm --network host -v "$DIR:/keys" gcr.io/projectsigstore/cosign:v2.2.4 verify --key /keys/cosign.pub --allow-insecure-registry localhost:5000/sc-signed:1.0 >/dev/null 2>&1; then
  echo "FAIL: Cosign signature verification failed for localhost:5000/sc-signed:1.0."
  exit 1
fi

echo "PASS: Image localhost:5000/sc-signed:1.0 signed and verified with Cosign."

