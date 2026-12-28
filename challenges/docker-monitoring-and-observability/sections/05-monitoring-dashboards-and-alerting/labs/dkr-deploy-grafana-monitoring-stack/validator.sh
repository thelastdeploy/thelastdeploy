#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/obs-labs/grafana-stack"
cd "$DIR"

for svc in prometheus grafana; do
  if [ -z "$(docker compose ps -q "$svc" 2>/dev/null || true)" ]; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

if ! curl -fsS http://localhost:3000/api/health 2>/dev/null | grep -q "ok"; then
  echo "FAIL: Grafana health endpoint http://localhost:3000/api/health did not return ok."
  exit 1
fi

echo "PASS: Local Prometheus + Grafana monitoring stack deployed."

