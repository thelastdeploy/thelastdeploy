#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/bind-mount/Dockerfile"
if ! grep -q "type=bind" "$DF"; then
  echo "FAIL: $DF must use RUN --mount=type=bind."
  exit 1
fi

if grep -qE "^COPY .*generate\.sh" "$DF"; then
  echo "FAIL: Do not COPY generate.sh into the image; use --mount=type=bind."
  exit 1
fi

if ! docker image inspect bk-bind-mount:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-bind-mount:1.0' not found."
  exit 1
fi

GEN=$(docker run --rm bk-bind-mount:1.0 cat /etc/generated.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$GEN" != "generated-from-bind-mount" ]; then
  echo "FAIL: Expected /etc/generated.txt to contain 'generated-from-bind-mount', got '$GEN'."
  exit 1
fi

if docker run --rm bk-bind-mount:1.0 test -e /tmp/generate.sh 2>/dev/null; then
  echo "FAIL: /tmp/generate.sh should not exist in the final image."
  exit 1
fi

echo "PASS: BuildKit bind mount executed script without adding it to image layers."

