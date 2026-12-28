#!/bin/bash
# validator.sh — docker-compose-development-workflows / 03-development-specific-configuration / dkr-override-development-service-commands
set -euo pipefail

if [ ! -f "$HOME/cdw-labs/cmd-ovr/compose.dev.yaml" ]; then
  echo "FAIL: $HOME/cdw-labs/cmd-ovr/compose.dev.yaml not found."
  exit 1
fi

CID=$(docker compose -p cdw-cmd ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cdw-cmd' is not running."
  exit 1
fi

MODE=$(docker compose -p cdw-cmd exec -T app cat /tmp/mode 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$MODE" != "dev-watch-mode" ]; then
  echo "FAIL: Expected /tmp/mode='dev-watch-mode', got '${MODE:-<missing>}'."
  exit 1
fi

echo "PASS: Development command override verified."
exit 0

