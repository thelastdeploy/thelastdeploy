#!/bin/bash
set -euo pipefail

REPORT="$HOME/sd-labs/diag-report/storage-report.txt"
if [[ ! -f "$REPORT" ]]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

if [[ "$(docker inspect -f '{{.State.Running}}' sd-diag-ctr 2>/dev/null || true)" != "true" ]]; then
  echo "FAIL: Container sd-diag-ctr is not running."
  exit 1
fi
D_DRV=$(docker info --format '{{.Driver}}')
ROOT_DIR=$(docker info --format '{{.DockerRootDir}}')
C_DRV=$(docker inspect -f '{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}' sd-diag-ctr 2>/dev/null || true)
[[ -n "$C_DRV" ]] || C_DRV="$D_DRV"
C_FS=$(docker exec sd-diag-ctr stat -fc %T / 2>/dev/null || true)
LAYERS=$(docker image inspect -f '{{len .RootFS.Layers}}' alpine:3.19)

if [[ -z "$C_DRV" || -z "$C_FS" ]]; then
  echo "FAIL: Container sd-diag-ctr is not running."
  exit 1
fi

grep -q "^DAEMON_DRIVER=$D_DRV$" "$REPORT" || { echo "FAIL: DAEMON_DRIVER mismatch (expected $D_DRV)"; exit 1; }
grep -q "^DOCKER_ROOT_DIR=$ROOT_DIR$" "$REPORT" || { echo "FAIL: DOCKER_ROOT_DIR mismatch (expected $ROOT_DIR)"; exit 1; }
grep -q "^CONTAINER_DRIVER=$C_DRV$" "$REPORT" || { echo "FAIL: CONTAINER_DRIVER mismatch (expected $C_DRV)"; exit 1; }
grep -q "^CONTAINER_ROOT_FSTYPE=$C_FS$" "$REPORT" || { echo "FAIL: CONTAINER_ROOT_FSTYPE mismatch (expected $C_FS)"; exit 1; }
grep -q "^IMAGE_LAYER_COUNT=$LAYERS$" "$REPORT" || { echo "FAIL: IMAGE_LAYER_COUNT mismatch (expected $LAYERS)"; exit 1; }

echo "PASS: Docker storage diagnostic report verified."

