#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 04-compose-project-naming-and-file-discovery / dkr-select-compose-files-explicitly
set -euo pipefail

CID=$(docker compose -p cmp-explicit ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in project 'cmp-explicit' is not running."
  exit 1
fi

LBL=$(docker inspect "$CID" --format '{{index .Config.Labels "env"}}')
if [ "$LBL" != "qa" ]; then
  echo "FAIL: Expected label env='qa' from compose.qa.yaml, got '$LBL'."
  exit 1
fi

echo "PASS: Explicit Compose files selected and merged."
exit 0

