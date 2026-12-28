#!/usr/bin/env bash
set -euo pipefail

for img in msb-api:1.0 msb-worker:1.0; do
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    echo "FAIL: Image '$img' not found."
    exit 1
  fi
  LIBS=$(docker run --rm "$img" cat /etc/common-libs 2>/dev/null | tr -d '\r\n' || true)
  if [ "$LIBS" != "common-libs-ok" ]; then
    echo "FAIL: Expected /etc/common-libs in $img, got '$LIBS'."
    exit 1
  fi
done

API_BIN=$(docker run --rm msb-api:1.0 cat /usr/local/bin/api 2>/dev/null | tr -d '\r\n' || true)
WORKER_BIN=$(docker run --rm msb-worker:1.0 cat /usr/local/bin/worker 2>/dev/null | tr -d '\r\n' || true)

if [ "$API_BIN" != "api-bin" ] || [ "$WORKER_BIN" != "worker-bin" ]; then
  echo "FAIL: Missing expected binary in msb-api:1.0 or msb-worker:1.0."
  exit 1
fi

echo "PASS: Common deps and builder stages reused across api and worker targets."

