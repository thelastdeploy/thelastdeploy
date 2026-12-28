#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/snap-concepts/concepts.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker info --format '{{.Driver}}')
if docker info 2>/dev/null | grep -qi "io.containerd.snapshotter"; then
  CIS="true"
else
  CIS="false"
fi
if [[ -f /etc/docker/daemon.json ]]; then
  DJSON="true"
else
  DJSON="false"
fi

grep -q "^DOCKER_DRIVER=$DRV$" "$OUT" || { echo "FAIL: DOCKER_DRIVER mismatch (expected $DRV)"; exit 1; }
grep -q "^CONTAINERD_IMAGE_STORE=$CIS$" "$OUT" || { echo "FAIL: CONTAINERD_IMAGE_STORE mismatch (expected $CIS)"; exit 1; }
grep -q "^DAEMON_JSON_EXISTS=$DJSON$" "$OUT" || { echo "FAIL: DAEMON_JSON_EXISTS mismatch (expected $DJSON)"; exit 1; }

echo "PASS: Containerd snapshotter concepts explored."

