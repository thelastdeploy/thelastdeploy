#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/cleanup-prod"
cd "$DIR"

if docker compose ps -a --format '{{.Name}}' 2>/dev/null | grep -q "legacy-worker"; then
  echo "FAIL: Orphaned 'legacy-worker' container still exists. Use --remove-orphans."
  exit 1
fi

DATA=$(docker compose exec -T db cat /data/important.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$DATA" != "keep-me" ]; then
  echo "FAIL: Persistent volume data '/data/important.txt' was lost or modified!"
  exit 1
fi

echo "PASS: Orphaned container removed while preserving persistent volume data."

