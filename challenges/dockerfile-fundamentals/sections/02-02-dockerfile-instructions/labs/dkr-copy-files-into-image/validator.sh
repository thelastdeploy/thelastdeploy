#!/bin/bash
# validator.sh — dockerfile-fundamentals / 02-dockerfile-instructions / dkr-copy-files-into-image
set -euo pipefail

if ! docker image inspect df-copy:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-copy:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm df-copy:1.0 cat /etc/app/app.conf 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "port=8080" ]; then
  echo "FAIL: Expected /etc/app/app.conf to contain 'port=8080', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: File copied into image via COPY."
exit 0

