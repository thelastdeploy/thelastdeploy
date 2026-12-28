#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 05-compose-file-merging-and-override-semantics / dkr-merge-multiple-compose-files
set -euo pipefail

CID=$(docker compose -p cmp-auto-merge ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in project 'cmp-auto-merge' is not running."
  exit 1
fi

TIER=$(docker inspect "$CID" --format '{{index .Config.Labels "tier"}}')
if [ "$TIER" != "frontend" ]; then
  echo "FAIL: Expected merged label tier='frontend', got '$TIER'."
  exit 1
fi

echo "PASS: Automatic compose.yaml + compose.override.yaml merge verified."
exit 0

