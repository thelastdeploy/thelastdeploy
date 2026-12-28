#!/bin/bash
# validator.sh — docker-compose-networking / 06-compose-networking-diagnostics / dkr-investigate-compose-network-configuration-errors
set -euo pipefail

FILE="$HOME/cn-labs/diag-err/compose.yaml"

if ! docker compose -f "$FILE" config --quiet >/dev/null 2>&1; then
  echo "FAIL: $FILE still fails 'docker compose config --quiet'."
  exit 1
fi

if ! docker compose -p cn-diag-err ps --services --filter status=running | grep -qx 'app'; then
  echo "FAIL: Service 'app' in 'cn-diag-err' is not running."
  exit 1
fi

echo "PASS: Compose network configuration error fixed."
exit 0

