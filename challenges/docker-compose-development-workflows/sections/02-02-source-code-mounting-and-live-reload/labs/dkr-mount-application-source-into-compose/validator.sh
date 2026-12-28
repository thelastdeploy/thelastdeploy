#!/bin/bash
# validator.sh — docker-compose-development-workflows / 02-source-code-mounting-and-live-reload / dkr-mount-application-source-into-compose
set -euo pipefail

OUT=$(curl -sf http://localhost:8097 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "<h1>v2</h1>" ]; then
  echo "FAIL: Expected http://localhost:8097 to serve '<h1>v2</h1>', got '${OUT:-<none>}'."
  exit 1
fi

echo "PASS: Source code bind-mounted and live-updated."
exit 0

