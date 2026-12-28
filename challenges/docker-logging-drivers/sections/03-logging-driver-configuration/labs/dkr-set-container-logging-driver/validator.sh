#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/log-labs/set-drv"
cd "$DIR"

CID=$(docker compose ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' "$CID")
if [ "$DRV" != "local" ]; then
  echo "FAIL: Expected LogConfig.Type=local on 'app', got '$DRV'."
  exit 1
fi

echo "PASS: Service 'app' configured with local logging driver."

