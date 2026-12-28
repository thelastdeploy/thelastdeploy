#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/reusable-dev"
cd "$PROJECT_DIR"

if [ ! -f "$PROJECT_DIR/compose.override.yaml" ]; then
  echo "FAIL: compose.override.yaml not found in $PROJECT_DIR."
  exit 1
fi

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
for svc in web store; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

CONFIG_JSON=$(docker compose config --format json 2>/dev/null || true)
if ! echo "$CONFIG_JSON" | python3 -c '
import json, sys
cfg = json.load(sys.stdin)
store = cfg.get("services", {}).get("store", {})
top_vols = cfg.get("volumes", {})
assert "store_data" in top_vols, "top-level store_data volume missing"
assert any(v.get("source") == "store_data" and v.get("target") == "/data" for v in store.get("volumes", [])), "store_data not mounted at /data"
' 2>/dev/null; then
  echo "FAIL: store service is not configured with named volume store_data at /data."
  exit 1
fi

APP_ENV_VAL=$(docker compose exec -T web printenv APP_ENV 2>/dev/null | tr -d '\r\n' || true)
if [ "$APP_ENV_VAL" != "development" ]; then
  echo "FAIL: Expected APP_ENV=development in 'web', got '$APP_ENV_VAL'."
  exit 1
fi

RESP=$(curl -fsS http://localhost:8096/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "reusable-workflow-ok" ]; then
  echo "FAIL: Expected 'reusable-workflow-ok' from http://localhost:8096/, got '$RESP'."
  exit 1
fi

echo "PASS: Reusable Compose development workflow is up and verified."

