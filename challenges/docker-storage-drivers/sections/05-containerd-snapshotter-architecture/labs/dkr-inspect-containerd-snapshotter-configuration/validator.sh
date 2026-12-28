#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/snap-config/config.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

SOCK="no"
[[ -S /run/containerd/containerd.sock ]] && SOCK="yes"

CTR="no"
command -v ctr >/dev/null 2>&1 && CTR="yes"

DRV=$(docker info --format '{{.Driver}}')

grep -q "^CONTAINERD_SOCK_EXISTS=$SOCK$" "$OUT" || { echo "FAIL: CONTAINERD_SOCK_EXISTS mismatch (expected $SOCK)"; exit 1; }
grep -q "^CTR_INSTALLED=$CTR$" "$OUT" || { echo "FAIL: CTR_INSTALLED mismatch (expected $CTR)"; exit 1; }
grep -q "^DOCKER_DRIVER=$DRV$" "$OUT" || { echo "FAIL: DOCKER_DRIVER mismatch (expected $DRV)"; exit 1; }

echo "PASS: Containerd snapshotter configuration inspected."

