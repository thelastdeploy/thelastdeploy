#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/cache-mount/Dockerfile"
if ! grep -q "type=cache" "$DF"; then
  echo "FAIL: $DF must use RUN --mount=type=cache."
  exit 1
fi

if ! docker image inspect bk-cache-mount:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-cache-mount:1.0' not found."
  exit 1
fi

HITS=$(docker run --rm bk-cache-mount:1.0 cat /etc/cache-hits 2>/dev/null | tr -d ' \r\n' || true)
if [ -z "$HITS" ] || [ "$HITS" -lt 2 ] 2>/dev/null; then
  echo "FAIL: Expected /etc/cache-hits >= 2 (build twice with --no-cache), got '$HITS'."
  exit 1
fi

if docker run --rm bk-cache-mount:1.0 test -e /var/cache/bkdemo/hits.log 2>/dev/null; then
  echo "FAIL: /var/cache/bkdemo/hits.log should not persist in the final image."
  exit 1
fi

echo "PASS: BuildKit cache mount persisted across builds without bloating the image."

