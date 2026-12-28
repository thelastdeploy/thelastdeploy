#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/merge-prod"
cd "$DIR"

CID=$(docker compose -f compose.yaml -f compose.prod.yaml -f compose.limits.yaml ps -q worker 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'worker' is not running."
  exit 1
fi

LOG_LVL=$(docker exec "$CID" printenv LOG_LEVEL 2>/dev/null | tr -d '\r\n' || true)
MEM=$(docker inspect --format '{{.HostConfig.Memory}}' "$CID" 2>/dev/null || echo 0)
RESTART=$(docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' "$CID" 2>/dev/null || true)

if [ "$LOG_LVL" != "warn" ] || [ "$RESTART" != "always" ] || [ "$MEM" -ne 67108864 ]; then
  echo "FAIL: Expected LOG_LEVEL=warn, restart=always, Memory=67108864; got '$LOG_LVL' / '$RESTART' / '$MEM'."
  exit 1
fi

echo "PASS: Merged base, production, and limit Compose configurations."

