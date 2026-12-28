#!/bin/bash
# validator.sh — docker-compose-networking / 06-compose-networking-diagnostics / dkr-debug-cross-project-network-communication
set -euo pipefail

if ! docker compose -p cn-p2 exec -T worker wget -qO- http://api >/dev/null 2>&1; then
  echo "FAIL: Project 'cn-p2' worker still cannot reach 'http://api' in 'cn-p1'."
  exit 1
fi

echo "PASS: Cross-project Compose network communication restored."
exit 0

