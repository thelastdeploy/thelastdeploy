#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-obj/container-info.json"
CID=$(docker inspect --format '{{.Id}}' cr-obj-ctr)

if [ ! -f "$OUT" ] || ! jq -e --arg cid "$CID" '.ID==$cid and .Spec.process' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid ctr containers info JSON for $CID."
  exit 1
fi

echo "PASS: containerd container object metadata inspected."

