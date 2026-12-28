#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-img-meta/info.json"
if [ ! -f "$OUT" ] || ( ! jq -e '(.Name and .Target.digest) or (.image.Name and .image.Target.digest) or (.manifests or .config.digest)' "$OUT" >/dev/null 2>&1 && ! (grep -q "alpine:3.18.5" "$OUT" && grep -q "sha256:" "$OUT") ); then
  echo "FAIL: $OUT must contain valid ctr images info JSON with Name and Target.digest."
  exit 1
fi

echo "PASS: containerd image metadata inspected."

