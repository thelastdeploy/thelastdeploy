#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 04-compose-project-naming-and-file-discovery / dkr-control-compose-project-name
set -euo pipefail

for p in cmp-alpha cmp-beta; do
  if ! docker compose -p "$p" ps --services --filter status=running | grep -qx 'web'; then
    echo "FAIL: Service 'web' is not running in project '$p'."
    exit 1
  fi
done

echo "PASS: Isolated Compose projects 'cmp-alpha' and 'cmp-beta' running."
exit 0

