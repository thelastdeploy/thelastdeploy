#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/fs-support/support.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ROOT_DIR=$(docker info --format '{{.DockerRootDir}}')
HOST_FS=$(stat -fc %T /)

grep -q "^DOCKER_ROOT_DIR=$ROOT_DIR$" "$OUT" || { echo "FAIL: DOCKER_ROOT_DIR mismatch (expected $ROOT_DIR)"; exit 1; }
grep -q "^HOST_ROOT_FSTYPE=$HOST_FS$" "$OUT" || { echo "FAIL: HOST_ROOT_FSTYPE mismatch (expected $HOST_FS)"; exit 1; }
grep -q "^DRIVER_STATUS_JSON=" "$OUT" || { echo "FAIL: DRIVER_STATUS_JSON missing"; exit 1; }

echo "PASS: Storage driver filesystem support inspected."

