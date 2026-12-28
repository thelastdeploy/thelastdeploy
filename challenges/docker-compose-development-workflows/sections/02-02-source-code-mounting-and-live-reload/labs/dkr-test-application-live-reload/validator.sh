#!/bin/bash
# validator.sh — docker-compose-development-workflows / 02-source-code-mounting-and-live-reload / dkr-test-application-live-reload
set -euo pipefail

FILE="$HOME/cdh-labs/reload_out.txt"
FILE="$HOME/cdw-labs/reload_out.txt"

LIVE=$(curl -sf http://localhost:8098 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$LIVE" != "reload-v2" ]; then
  echo "FAIL: Expected http://localhost:8098 to serve 'reload-v2', got '${LIVE:-<none>}'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ "$(tr -d '\r\n' < "$FILE" | xargs)" != "reload-v2" ]; then
  echo "FAIL: Expected $FILE to contain 'reload-v2'."
  exit 1
fi

echo "PASS: Application live reload verified."
exit 0

