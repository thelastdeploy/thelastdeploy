#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 04-build-cache-fundamentals / dkr-identify-build-cache-invalidation
set -euo pipefail

FILE="$HOME/bc-labs/invalidation.txt"

if ! docker image inspect bc-inv:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-inv:1.0' not found."
  exit 1
fi

APP_VAL=$(docker run --rm bc-inv:1.0 cat /app.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$APP_VAL" != "v2" ]; then
  echo "FAIL: Expected /app.txt inside bc-inv:1.0 to be 'v2', got '${APP_VAL:-<missing>}'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

TRIG=$(grep -E '^trigger=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
DOWN=$(grep -E '^downstream_rebuilt=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$TRIG" != "COPY" ] || [ "$DOWN" != "yes" ]; then
  echo "FAIL: Expected trigger=COPY and downstream_rebuilt=yes in $FILE."
  exit 1
fi

echo "PASS: Build cache invalidation identified and rebuilt."
exit 0

