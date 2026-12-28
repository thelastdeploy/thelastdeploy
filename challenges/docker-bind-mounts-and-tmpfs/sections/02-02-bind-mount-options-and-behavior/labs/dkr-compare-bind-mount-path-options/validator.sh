#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 02-bind-mount-options-and-behavior / dkr-compare-bind-mount-path-options
set -euo pipefail

if [ ! -d "$HOME/bm-labs/path-test/missing" ]; then
  echo "FAIL: Host directory $HOME/bm-labs/path-test/missing does not exist."
  exit 1
fi

if ! docker inspect bm-mount-ok >/dev/null 2>&1 || [ "$(docker inspect bm-mount-ok --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-mount-ok' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect bm-mount-ok --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e --arg src "$HOME/bm-labs/path-test/missing" '.[] | select(.Type=="bind" and .Source==$src and .Destination=="/mnt/data")' >/dev/null 2>&1; then
  echo "FAIL: Expected bind mount from '$HOME/bm-labs/path-test/missing' to '/mnt/data'."
  exit 1
fi

echo "PASS: Bind mount path behavior verified."
exit 0

