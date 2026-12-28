#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect rti-init-img:fixed >/dev/null 2>&1; then
  echo "FAIL: Image 'rti-init-img:fixed' not found."
  exit 1
fi

EXIT_C=$(docker inspect --format '{{.State.ExitCode}}' rti-init-fixed 2>/dev/null || echo 999)
if [ "$EXIT_C" -ne 0 ] || ! docker logs rti-init-fixed 2>&1 | grep -q "init-ok"; then
  echo "FAIL: Container 'rti-init-fixed' did not exit 0 with 'init-ok'."
  exit 1
fi

echo "PASS: Container runtime initialization permission failure fixed."

