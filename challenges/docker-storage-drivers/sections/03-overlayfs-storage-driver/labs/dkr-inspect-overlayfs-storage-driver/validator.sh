#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/ofs-driver/driver.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if [[ "$(docker inspect -f '{{.State.Running}}' sd-ofs-ctr 2>/dev/null || true)" != "true" ]]; then
  echo "FAIL: Container sd-ofs-ctr is not running."
  exit 1
fi
D_DRV=$(docker info --format '{{.Driver}}')
C_DRV=$(docker inspect -f '{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}' sd-ofs-ctr 2>/dev/null || true)
[[ -n "$C_DRV" ]] || C_DRV="$D_DRV"

grep -q "^DAEMON_DRIVER=$D_DRV$" "$OUT" || { echo "FAIL: DAEMON_DRIVER mismatch (expected $D_DRV)"; exit 1; }
grep -q "^CONTAINER_DRIVER=$C_DRV$" "$OUT" || { echo "FAIL: CONTAINER_DRIVER mismatch (expected $C_DRV)"; exit 1; }

echo "PASS: OverlayFS storage driver inspected."

