#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/local-db"
cd "$PROJECT_DIR"

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "dev-db"; then
  echo "FAIL: Service 'dev-db' is not running."
  exit 1
fi

CONFIG_JSON=$(docker compose config --format json 2>/dev/null || true)
if ! echo "$CONFIG_JSON" | python3 -c '
import json, sys
cfg = json.load(sys.stdin)
svc = cfg.get("services", {}).get("dev-db", {})
env = svc.get("environment", {})
vols = svc.get("volumes", [])
top_vols = cfg.get("volumes", {})
assert env.get("DB_NAME") == "app_dev", "DB_NAME must be app_dev"
assert env.get("DB_USER") == "devuser", "DB_USER must be devuser"
assert "dev_db_data" in top_vols, "top-level dev_db_data volume missing"
assert any(v.get("source") == "dev_db_data" and v.get("target") == "/var/lib/devdb" for v in vols), "dev_db_data not mounted at /var/lib/devdb"
' 2>/dev/null; then
  echo "FAIL: compose.yaml does not match required named volume and environment configuration."
  exit 1
fi

SEED_VAL=$(docker compose exec -T dev-db cat /var/lib/devdb/seed.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$SEED_VAL" != "seeded=true" ]; then
  echo "FAIL: Expected /var/lib/devdb/seed.txt to contain 'seeded=true', got '$SEED_VAL'."
  exit 1
fi

echo "PASS: Local development database configured with named volume and persistent seed data."

