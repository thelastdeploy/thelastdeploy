#!/bin/bash
# validator.sh — dockerfile-fundamentals / 02-dockerfile-instructions / dkr-configure-image-entrypoint-and-command
set -euo pipefail

if ! docker image inspect df-entry:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-entry:1.0' not found."
  exit 1
fi

DEF=$(docker run --rm df-entry:1.0 | tr -d '\r\n' | xargs)
if [ "$DEF" != "default-msg" ]; then
  echo "FAIL: Expected default output 'default-msg', got '$DEF'."
  exit 1
fi

CUST=$(docker run --rm df-entry:1.0 custom-msg | tr -d '\r\n' | xargs)
if [ "$CUST" != "custom-msg" ]; then
  echo "FAIL: Expected overridden output 'custom-msg', got '$CUST'."
  exit 1
fi

echo "PASS: ENTRYPOINT and CMD behavior verified."
exit 0

