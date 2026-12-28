#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/fs-layers/layers.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if [[ "$(docker inspect -f '{{.State.Running}}' sd-layers-ctr 2>/dev/null || true)" != "true" ]]; then
  echo "FAIL: Container sd-layers-ctr is not running."
  exit 1
fi
EXPECTED_DRIVER=$(docker inspect -f '{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}' sd-layers-ctr 2>/dev/null || true)
[[ -n "$EXPECTED_DRIVER" ]] || EXPECTED_DRIVER=$(docker info --format '{{.Driver}}')
EXPECTED_FS=$(docker exec sd-layers-ctr stat -fc %T / 2>/dev/null || true)
if [[ -z "$EXPECTED_DRIVER" || -z "$EXPECTED_FS" ]]; then
  echo "FAIL: Container sd-layers-ctr is not running."
  exit 1
fi

grep -q "^DRIVER=$EXPECTED_DRIVER$" "$OUT" || { echo "FAIL: DRIVER mismatch (expected $EXPECTED_DRIVER)"; exit 1; }
grep -q "^ROOT_FSTYPE=$EXPECTED_FS$" "$OUT" || { echo "FAIL: ROOT_FSTYPE mismatch (expected $EXPECTED_FS)"; exit 1; }

echo "PASS: Container filesystem layers inspected."

