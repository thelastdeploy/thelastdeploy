#!/bin/bash
# validator.sh — dockerfile-fundamentals / 05-building-and-running-custom-images / dkr-build-custom-application-image
set -euo pipefail

if ! docker image inspect df-custom-app:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-custom-app:1.0' not found."
  exit 1
fi

ENTRY=$(docker image inspect df-custom-app:1.0 --format '{{json .Config.Entrypoint}}')
if ! echo "$ENTRY" | jq -e '. == ["/usr/local/bin/start.sh"]' >/dev/null 2>&1; then
  echo "FAIL: Expected Entrypoint ['/usr/local/bin/start.sh'], got: $ENTRY"
  exit 1
fi

OUT=$(docker run --rm df-custom-app:1.0 | tr -d '\r\n' | xargs)
if [ "$OUT" != "app-started:prod" ]; then
  echo "FAIL: Expected 'app-started:prod', got '$OUT'."
  exit 1
fi

echo "PASS: Custom application image built and verified."
exit 0

