#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/rl-labs/ports"
cd "$DIR"

if [ -z "$(docker compose ps -q web 2>/dev/null || true)" ]; then
  echo "FAIL: Service 'web' is not running."
  exit 1
fi

if ! curl -fsS http://localhost:8110/ >/dev/null 2>&1; then
  echo "FAIL: Service 'web' is not reachable on http://localhost:8110/."
  exit 1
fi

echo "PASS: Service 'web' published on unprivileged port 8110."

