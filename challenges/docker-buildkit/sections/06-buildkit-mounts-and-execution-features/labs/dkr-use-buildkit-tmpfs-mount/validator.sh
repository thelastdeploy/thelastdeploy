#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/tmpfs-mount/Dockerfile"
if ! grep -q "type=tmpfs" "$DF"; then
  echo "FAIL: $DF must use RUN --mount=type=tmpfs."
  exit 1
fi

if ! docker image inspect bk-tmpfs-mount:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-tmpfs-mount:1.0' not found."
  exit 1
fi

DONE=$(docker run --rm bk-tmpfs-mount:1.0 cat /etc/tmpfs-done 2>/dev/null | tr -d '\r\n' || true)
if [ "$DONE" != "tmpfs-ok" ]; then
  echo "FAIL: Expected /etc/tmpfs-done to contain 'tmpfs-ok', got '$DONE'."
  exit 1
fi

if docker run --rm bk-tmpfs-mount:1.0 test -e /tmp/scratch/temp.dat 2>/dev/null; then
  echo "FAIL: /tmp/scratch/temp.dat persisted into the final image."
  exit 1
fi

echo "PASS: BuildKit tmpfs mount isolated ephemeral scratch data."

