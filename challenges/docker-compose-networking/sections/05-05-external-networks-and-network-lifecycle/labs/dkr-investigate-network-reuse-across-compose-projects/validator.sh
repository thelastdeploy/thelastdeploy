#!/bin/bash
# validator.sh — docker-compose-networking / 05-external-networks-and-network-lifecycle / dkr-investigate-network-reuse-across-compose-projects
set -euo pipefail

CID=$(docker compose -p cn-proj-b ps -q client 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'client' in 'cn-proj-b' is not running."
  exit 1
fi

if ! docker compose -p cn-proj-b exec -T client wget -qO- http://backend >/dev/null 2>&1; then
  echo "FAIL: Project B 'client' cannot reach Project A 'backend' over 'cn-shared-bus'."
  exit 1
fi

echo "PASS: Cross-project communication over shared external network verified."
exit 0

